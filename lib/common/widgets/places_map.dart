import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show Factory, listEquals;
import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../../core/services/walking_route_service.dart';
import '../models/place_model.dart';

/// Places on a Mapbox map (Standard style: faded by day, night preset in
/// dark mode).
///
/// [numbered] draws numbered pins joined by the walking route in list order
/// (a day plan, see [WalkingRouteService]; straight lines until it loads or
/// when it cannot). The route draws itself from the first stop to the last
/// a few times, then stays (still with reduce motion). Otherwise plain pins
/// with the place name (favorites). Tapping a pin calls [onTapPlace].
/// [bottomInset] and [topInset] keep pins, route, logo and attribution
/// clear of a sheet below and buttons above. [people] are drawn above the
/// pins as discs with their initial (trip members).
class PlacesMap extends StatefulWidget {
  const PlacesMap({
    super.key,
    required this.places,
    this.people = const [],
    this.numbered = false,
    this.bottomInset = 0,
    this.topInset = 0,
    this.onTapPlace,
    this.inScrollView = false,
  });

  final List<PlaceModel> places;
  final List<MapPerson> people;
  final bool numbered;
  final double bottomInset;

  /// Height covered at the top (status bar, floating back button).
  final double topInset;
  final void Function(PlaceModel place)? onTapPlace;

  /// Inside a scroll view or swipeable tabs: the map keeps every drag, so
  /// panning does not scroll or switch the page.
  final bool inScrollView;

  @override
  State<PlacesMap> createState() => _PlacesMapState();
}

/// Someone on the map: their initial on a disc in their colour.
@immutable
class MapPerson {
  const MapPerson({
    required this.id,
    required this.initial,
    required this.color,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String initial;
  final Color color;
  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is MapPerson &&
      other.id == id &&
      other.initial == initial &&
      other.color == color &&
      other.lat == lat &&
      other.lng == lng;

  @override
  int get hashCode => Object.hash(id, initial, color, lat, lng);
}

/// Above this many plain pins the names are left off.
const _maxLabels = 6;

/// Standard style colours by day (CSS strings, as Mapbox expects them):
/// water a pale grey-blue, parks a soft sage, both close to the app's cream.
const _mapWater = '#D8E2E4';
const _mapGreen = '#E1E8D3';

/// The day's route: a pale full line and a strong one that draws itself.
const _routeSource = 'day-route';
const _routeBase = 'day-route-base';
const _routeLineLayer = 'day-route-line';

/// One draw of the route: grow from the first stop, hold, drain towards the
/// last, rest; [_routeLoops] times, then the full line stays.
const _grow = 1100, _hold = 600, _drain = 1100, _rest = 500;
const _cycle = _grow + _hold + _drain + _rest;
const _routeLoops = 3;

class _PlacesMapState extends State<PlacesMap> {
  MapboxMap? _map;
  PointAnnotationManager? _pins;
  bool _routeReady = false;
  PointAnnotationManager? _people;
  final _walking = WalkingRouteService();

  /// The line currently drawn (straight or walking), for the camera.
  List<Position> _routeLine = const [];

  /// Bumped on every redraw, so a late walking route for old stops is
  /// dropped.
  int _routeRequest = 0;
  Timer? _routeAnimation;
  bool _trimBusy = false;
  bool _fittedOnce = false;
  bool _peopleFitted = false;
  Cancelable? _tapSubscription;
  final Map<String, PlaceModel> _byAnnotation = {};

  /// Set once: a new viewport on rebuild would start a camera transition
  /// racing [_fitCamera]. Without places yet it shows the whole world.
  late final _viewport = CameraViewportState(
    center: Point(coordinates: _center(widget.places)),
    zoom: switch (widget.places.length) { 0 => 1, 1 => 15, _ => 12 },
  );

  @override
  void didUpdateWidget(PlacesMap old) {
    super.didUpdateWidget(old);
    final changed = old.numbered != widget.numbered ||
        old.places.length != widget.places.length ||
        !_sameOrder(old.places, widget.places);
    if (changed) _drawPlaces();
    if (!listEquals(old.people, widget.people)) _drawPeople();
  }

  @override
  void dispose() {
    _routeAnimation?.cancel();
    _tapSubscription?.cancel();
    super.dispose();
  }

  Future<void> _onMapCreated(MapboxMap map) async {
    _map = map;
    final inset = widget.bottomInset + 8;
    await map.scaleBar.updateSettings(ScaleBarSettings(enabled: false));
    await map.compass.updateSettings(CompassSettings(enabled: false));
    // Logo and attribution must stay visible (Mapbox terms): lift them
    // above the sheet instead of hiding them.
    await map.logo.updateSettings(LogoSettings(marginBottom: inset));
    await map.attribution
        .updateSettings(AttributionSettings(marginBottom: inset));
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    final map = _map;
    if (map == null || !mounted) return;
    if (Theme.of(context).brightness == Brightness.dark) {
      await map.setStyleImportConfigProperty('basemap', 'lightPreset', 'night');
    } else {
      // Quiet colours by day, so the route and the pins carry the map.
      // Older Standard style versions have no theme; then it stays default.
      await _config(map, 'theme', 'faded');
      // Water and parks in soft, warm tones instead of strong blue and
      // green, so the canals of a city do not outshine the route.
      await _config(map, 'colorWater', _mapWater);
      await _config(map, 'colorGreenspace', _mapGreen);
    }
    // Metro and bus stops crowd a walking map.
    await _config(map, 'showTransitLabels', false);
    // Our pins are the content; Mapbox's own POI labels only compete.
    await map.setStyleImportConfigProperty(
        'basemap', 'showPointOfInterestLabels', false);
    // Seen from straight above, 3D buildings look like flat footprints but
    // cost tile data and GPU time; flat ones load and draw faster.
    await map.setStyleImportConfigProperty('basemap', 'show3dObjects', false);
    await _addRouteLayers(map);
    _pins = await map.annotations.createPointAnnotationManager();
    // Created last, so people stay above the pins.
    _people = await map.annotations.createPointAnnotationManager();
    _tapSubscription = _pins!.tapEvents(onTap: (annotation) {
      final place = _byAnnotation[annotation.id];
      if (place != null) widget.onTapPlace?.call(place);
    });
    await _drawPlaces();
    await _drawPeople();
  }

  /// One setting of the Standard style; settings an older style version
  /// does not know are left out.
  Future<void> _config(MapboxMap map, String key, Object value) async {
    try {
      await map.setStyleImportConfigProperty('basemap', key, value);
    } catch (_) {}
  }

  Future<void> _drawPeople() async {
    final people = _people;
    if (people == null || !mounted) return;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    await people.deleteAll();
    if (widget.people.isEmpty) return;
    await people.createMulti([
      for (final p in widget.people)
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(p.lng, p.lat)),
          image: await _personImage(p.initial, p.color, ratio),
        ),
    ]);
    // Without places the camera would stay on the whole world; fitted once,
    // so someone walking does not pull the map away from the user.
    if (widget.places.isEmpty && !_peopleFitted) {
      _peopleFitted = true;
      await _fitCamera();
    }
  }

  /// Source and the two route layers, below the pins (added before them).
  Future<void> _addRouteLayers(MapboxMap map) async {
    final color = Theme.of(context).colorScheme.primary.toARGB32();
    await map.addSource(GeoJsonSource(
      id: _routeSource,
      data: _lineJson(const []),
      // Needed for line-trim-offset, which draws the line bit by bit.
      lineMetrics: true,
    ));
    await map.addLayer(LineLayer(
      id: _routeBase,
      sourceId: _routeSource,
      lineColor: color,
      lineOpacity: 0.28,
      lineWidth: 7,
      lineCap: LineCap.ROUND,
      lineJoin: LineJoin.ROUND,
    ));
    await map.addLayer(LineLayer(
      id: _routeLineLayer,
      sourceId: _routeSource,
      lineColor: color,
      lineWidth: 4.5,
      lineCap: LineCap.ROUND,
      lineJoin: LineJoin.ROUND,
      lineTrimOffset: [0, 0],
    ));
    _routeReady = true;
  }

  /// Draws [line] as the route, refits the camera and replays the drawing.
  Future<void> _showRoute(List<Position> line) async {
    final map = _map;
    if (map == null || !_routeReady || !mounted) return;
    _routeLine = line;
    await map.setStyleSourceProperty(_routeSource, 'data', _lineJson(line));
    await _fitCamera();
    _animateRoute();
  }

  /// Trim on the strong line: the part between `a` and `b` (0 = first stop,
  /// 1 = last) is hidden. Frames are skipped while one is still on its way.
  Future<void> _setTrim(double a, double b) async {
    final map = _map;
    if (map == null || _trimBusy) return;
    _trimBusy = true;
    try {
      await map
          .setStyleLayerProperty(_routeLineLayer, 'line-trim-offset', [a, b]);
    } catch (_) {
    } finally {
      _trimBusy = false;
    }
  }

  void _animateRoute() {
    _routeAnimation?.cancel();
    if (!mounted || _routeLine.length < 2) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      unawaited(_setTrim(0, 0));
      return;
    }
    final started = DateTime.now();
    _routeAnimation = Timer.periodic(const Duration(milliseconds: 33), (t) {
      final ms = DateTime.now().difference(started).inMilliseconds;
      if (!mounted || ms >= _cycle * _routeLoops) {
        t.cancel();
        _trimBusy = false;
        unawaited(_setTrim(0, 0));
        return;
      }
      final c = ms % _cycle;
      final (a, b) = c < _grow
          ? (Curves.easeInOutCubic.transform(c / _grow), 1.0)
          : c < _grow + _hold
              ? (0.0, 0.0)
              : c < _grow + _hold + _drain
                  ? (
                      0.0,
                      Curves.easeInOutCubic
                          .transform((c - _grow - _hold) / _drain)
                    )
                  : (0.0, 1.0);
      unawaited(_setTrim(a, b));
    });
  }

  Future<void> _drawPlaces() async {
    final map = _map, pins = _pins;
    if (map == null || pins == null || !_routeReady || !mounted) return;
    final places = widget.places;
    final scheme = Theme.of(context).colorScheme;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    await pins.deleteAll();
    _byAnnotation.clear();
    final request = ++_routeRequest;
    _routeAnimation?.cancel();
    _routeLine = const [];
    await map.setStyleSourceProperty(_routeSource, 'data', _lineJson(const []));
    if (places.isEmpty) return;

    // Names only while they fit; with many pins (favorites in a city) they
    // pile up, and a tap opens the place anyway.
    final labels = !widget.numbered && places.length <= _maxLabels;
    final plainPin =
        widget.numbered ? null : await _pinImage(null, scheme.primary, ratio);
    final lang = mounted ? Localizations.localeOf(context).languageCode : 'en';
    final options = <PointAnnotationOptions>[
      for (final (i, place) in places.indexed)
        PointAnnotationOptions(
          geometry: Point(coordinates: _position(place)),
          image: plainPin ?? await _pinImage(i + 1, scheme.primary, ratio),
          textField: labels ? place.nameFor(lang) : null,
          textSize: 12,
          textOffset: [0, 1.6],
          textAnchor: TextAnchor.TOP,
          textColor: (dark ? Colors.white : Colors.black).toARGB32(),
          textHaloColor: (dark ? Colors.black : Colors.white).toARGB32(),
          textHaloWidth: 1.2,
        ),
    ];
    // One call for all pins: creating them one by one took seconds.
    final created = await pins.createMulti(options);
    for (final (i, annotation) in created.indexed) {
      if (annotation != null) _byAnnotation[annotation.id] = places[i];
    }
    if (!widget.numbered || places.length < 2) {
      await _fitCamera();
      return;
    }
    // Straight lines at once, the walking route as soon as it is there.
    await _showRoute([for (final p in places) _position(p)]);
    final walk = await _walking
        .route([for (final p in places) (lng: p.lng, lat: p.lat)]);
    if (walk == null || request != _routeRequest || !mounted) return;
    // The walk starts and ends on the nearest path; join it to the pins.
    await _showRoute([
      _position(places.first),
      for (final p in walk) Position(p.lng, p.lat),
      _position(places.last),
    ]);
  }

  Future<void> _fitCamera() async {
    final map = _map;
    // The whole route, not only the stops: a walk can bend outside them.
    final points = widget.places.isNotEmpty
        ? [for (final p in widget.places) _position(p), ..._routeLine]
        : [for (final p in widget.people) Position(p.lng, p.lat)];
    if (map == null || points.isEmpty) return;
    if (points.length == 1) {
      await _moveCamera(CameraOptions(
        center: Point(coordinates: points.first),
        zoom: 15,
        padding: MbxEdgeInsets(
          top: widget.topInset,
          left: 0,
          bottom: widget.bottomInset,
          right: 0,
        ),
      ));
      return;
    }
    final camera = await map.cameraForCoordinatesPadding(
      [for (final p in points) Point(coordinates: p)],
      CameraOptions(),
      // Room for the pins (about 17 pt each side of their point); at the
      // bottom also for the Mapbox logo, lifted 8 pt above the sheet.
      MbxEdgeInsets(
        top: widget.topInset + 40,
        left: 40,
        bottom: widget.bottomInset + 56,
        right: 40,
      ),
      16,
      null,
    );
    await _moveCamera(camera);
  }

  /// The first fit jumps; later ones (another day, the walking route)
  /// glide there, unless reduce motion is on.
  Future<void> _moveCamera(CameraOptions camera) async {
    final map = _map;
    if (map == null || !mounted) return;
    if (!_fittedOnce || MediaQuery.disableAnimationsOf(context)) {
      _fittedOnce = true;
      await map.setCamera(camera);
      return;
    }
    await map.easeTo(camera, MapAnimationOptions(duration: 700));
  }

  @override
  Widget build(BuildContext context) {
    return MapWidget(
      key: const ValueKey('places-map'),
      styleUri: MapboxStyles.STANDARD,
      viewport: _viewport,
      onMapCreated: _onMapCreated,
      onStyleLoadedListener: _onStyleLoaded,
      gestureRecognizers: widget.inScrollView
          ? {Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new)}
          : null,
    );
  }
}

Position _position(PlaceModel p) => Position(p.lng, p.lat);

/// [line] as GeoJSON for the route source; empty without two points.
String _lineJson(List<Position> line) => jsonEncode(line.length < 2
    ? {'type': 'FeatureCollection', 'features': []}
    : {
        'type': 'Feature',
        'properties': {},
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            for (final p in line) [p.lng, p.lat]
          ],
        },
      });

Position _center(List<PlaceModel> places) {
  if (places.isEmpty) return Position(0, 0);
  var south = places.first.lat, north = south;
  var west = places.first.lng, east = west;
  for (final p in places) {
    south = math.min(south, p.lat);
    north = math.max(north, p.lat);
    west = math.min(west, p.lng);
    east = math.max(east, p.lng);
  }
  return Position((west + east) / 2, (south + north) / 2);
}

bool _sameOrder(List<PlaceModel> a, List<PlaceModel> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i].id != b[i].id) return false;
  }
  return true;
}

/// Tinted disc with a white ring and an optional number, as PNG bytes.
Future<Uint8List> _pinImage(int? number, Color color, double ratio) async {
  final size = number == null ? 24.0 : 34.0;
  final recorder = ui.PictureRecorder();
  final canvas =
      Canvas(recorder, Rect.fromLTWH(0, 0, size * ratio, size * ratio))
        ..scale(ratio);
  final center = Offset(size / 2, size / 2);
  canvas.drawCircle(
    center.translate(0, 1),
    size / 2 - 1,
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
  );
  canvas.drawCircle(center, size / 2 - 2, Paint()..color = Colors.white);
  canvas.drawCircle(center, size / 2 - 5, Paint()..color = color);
  if (number != null) {
    final painter = TextPainter(
      text: TextSpan(
        text: '$number',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }
  final image = await recorder
      .endRecording()
      .toImage((size * ratio).round(), (size * ratio).round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}

/// A member's disc: their initial on their colour, white ring, shadow.
Future<Uint8List> _personImage(
    String initial, Color color, double ratio) async {
  const size = 36.0;
  final recorder = ui.PictureRecorder();
  final canvas =
      Canvas(recorder, Rect.fromLTWH(0, 0, size * ratio, size * ratio))
        ..scale(ratio);
  const center = Offset(size / 2, size / 2);
  canvas.drawCircle(
    center.translate(0, 1.5),
    size / 2 - 1,
    Paint()
      ..color = const Color(0x55000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
  );
  canvas.drawCircle(center, size / 2 - 2, Paint()..color = Colors.white);
  canvas.drawCircle(center, size / 2 - 4.5, Paint()..color = color);
  final painter = TextPainter(
    text: TextSpan(
      text: initial,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  final image = await recorder
      .endRecording()
      .toImage((size * ratio).round(), (size * ratio).round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  return bytes!.buffer.asUint8List();
}
