import 'dart:math' as math;

import 'package:flutter/material.dart';

part 'city_scene_landmarks.dart';
part 'city_scene_landmarks_world.dart';

/// Time of day of an animated city picture.
enum SceneTime { day, sunset, night }

/// An animated, flat illustration of a curated city's best-known sight, as
/// a trip cover: the landmark over the city's typical houses, with water or
/// a square in front, drifting clouds, birds and something passing by.
///
/// The sky follows the local time in the city unless [time] is given.
/// [animate] false paints one still frame (small list pictures); reduced
/// motion does the same.
class CityScene extends StatefulWidget {
  const CityScene({
    super.key,
    required this.cityId,
    this.time,
    this.animate = true,
  });

  final String cityId;
  final SceneTime? time;
  final bool animate;

  /// Whether [cityId] has a drawn picture (otherwise show its photo).
  static bool supports(String? cityId) => _landmarks.containsKey(cityId);

  /// The cities with a drawn picture.
  static Iterable<String> get cityIds => _landmarks.keys;

  /// Day, sunset (also dawn) or night at the city right now.
  static SceneTime localTime(String cityId, [DateTime? now]) {
    final clock = _clocks[cityId];
    final utc = (now ?? DateTime.now()).toUtc();
    if (clock == null) return SceneTime.day;
    final (offset, rule) = clock;
    final local = utc.add(Duration(
        minutes: ((offset + (_isDst(rule, utc) ? 1 : 0)) * 60).round()));
    final hour = local.hour + local.minute / 60;
    if (hour >= 7.5 && hour < 17.5) return SceneTime.day;
    if ((hour >= 17.5 && hour < 20.5) || (hour >= 5.5 && hour < 7.5)) {
      return SceneTime.sunset;
    }
    return SceneTime.night;
  }

  @override
  State<CityScene> createState() => _CitySceneState();
}

class _CitySceneState extends State<CityScene>
    with SingleTickerProviderStateMixin {
  // One long loop; everything in the scene repeats within it.
  static const _loop = 120.0;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 120),
    value: 0.1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CityScene old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = !widget.animate || MediaQuery.of(context).disableAnimations;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landmark = _landmarks[widget.cityId];
    if (landmark == null) return const SizedBox.expand();
    final time = widget.time ?? CityScene.localTime(widget.cityId);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ScenePainter(landmark, _c.value * _loop, time),
        ),
      ),
    );
  }
}

// --- Local time -------------------------------------------------------------

enum _Dst { none, eu, us }

/// Standard UTC offset in hours and the summer time rule per city.
const _clocks = <String, (double, _Dst)>{
  'us_los_angeles': (-8, _Dst.us),
  'us_san_francisco': (-8, _Dst.us),
  'us_new_york': (-5, _Dst.us),
  'gb_london': (0, _Dst.eu),
  'pt_lisbon': (0, _Dst.eu),
  'fr_paris': (1, _Dst.eu),
  'de_hamburg': (1, _Dst.eu),
  'de_berlin': (1, _Dst.eu),
  'de_munich': (1, _Dst.eu),
  'de_cologne': (1, _Dst.eu),
  'at_vienna': (1, _Dst.eu),
  'ch_zurich': (1, _Dst.eu),
  'nl_amsterdam': (1, _Dst.eu),
  'es_barcelona': (1, _Dst.eu),
  'es_madrid': (1, _Dst.eu),
  'it_rome': (1, _Dst.eu),
  'it_milan': (1, _Dst.eu),
  'cz_prague': (1, _Dst.eu),
  'dk_copenhagen': (1, _Dst.eu),
  'gr_athens': (2, _Dst.eu),
  'tr_istanbul': (3, _Dst.none),
  'ae_dubai': (4, _Dst.none),
  'th_bangkok': (7, _Dst.none),
  'sg_singapore': (8, _Dst.none),
  'jp_tokyo': (9, _Dst.none),
};

bool _isDst(_Dst rule, DateTime utc) {
  DateTime lastSunday(int year, int month) {
    var d = DateTime.utc(year, month + 1, 0);
    while (d.weekday != DateTime.sunday) {
      d = d.subtract(const Duration(days: 1));
    }
    return d;
  }

  DateTime nthSunday(int year, int month, int n) {
    var d = DateTime.utc(year, month, 1);
    while (d.weekday != DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d.add(Duration(days: 7 * (n - 1)));
  }

  final y = utc.year;
  switch (rule) {
    case _Dst.none:
      return false;
    case _Dst.eu:
      // 01:00 UTC on the last Sundays of March and October.
      final start = lastSunday(y, 3).add(const Duration(hours: 1));
      final end = lastSunday(y, 10).add(const Duration(hours: 1));
      return !utc.isBefore(start) && utc.isBefore(end);
    case _Dst.us:
      // About 02:00 local (10:00 UTC) on the 2nd Sunday of March and the
      // 1st Sunday of November.
      final start = nthSunday(y, 3, 2).add(const Duration(hours: 10));
      final end = nthSunday(y, 11, 1).add(const Duration(hours: 9));
      return !utc.isBefore(start) && utc.isBefore(end);
  }
}

// --- Shared scene -----------------------------------------------------------

/// What lies in front of the landmark.
enum _Ground { water, square }

/// The shape of the houses left and right of the landmark.
enum _Roof { mansard, gable, flat, low }

class _Houses {
  const _Houses(this.shape, this.walls, this.roof);

  final _Roof shape;
  final List<Color> walls;
  final Color roof;
}

enum _VehicleKind { bus, tram, scooter }

class _Vehicle {
  const _Vehicle(this.kind, this.color);

  final _VehicleKind kind;
  final Color color;
}

/// The colours that change with the time of day.
class _Sky {
  const _Sky({
    required this.sky,
    required this.glow,
    required this.cloud,
    required this.far,
    required this.trees,
    required this.water,
    required this.shine,
    required this.paving,
  });

  final List<Color> sky;
  final Color glow, cloud, far, trees, water, shine, paving;

  static const day = _Sky(
    sky: [Color(0xFF7CC8F0), Color(0xFFBFE6F7), Color(0xFFF2FAEA)],
    glow: Color(0xFFFFF3B0),
    cloud: Color(0xFFFFFFFF),
    far: Color(0xFFB9D3DE),
    trees: Color(0xFF5E9E5B),
    water: Color(0xFF4F9CC4),
    shine: Color(0xFFD5EEF8),
    paving: Color(0xFFE3D7C1),
  );

  static const sunset = _Sky(
    sky: [Color(0xFF4E5AA8), Color(0xFFE9897A), Color(0xFFFFC98A)],
    glow: Color(0xFFFFB25C),
    cloud: Color(0xFFFFB9A0),
    far: Color(0xFFB57C8A),
    trees: Color(0xFF4D4458),
    water: Color(0xFF6A5B9A),
    shine: Color(0xFFFFC08A),
    paving: Color(0xFF9C6E7E),
  );

  static const night = _Sky(
    sky: [Color(0xFF0B1430), Color(0xFF1B2856), Color(0xFF34407A)],
    glow: Color(0xFFFFE7A3),
    cloud: Color(0xFF3A4678),
    far: Color(0xFF283466),
    trees: Color(0xFF16213D),
    water: Color(0xFF152045),
    shine: Color(0xFFFFC85A),
    paving: Color(0xFF242C52),
  );
}

/// Drawing helpers shared by the scene and the landmarks.
class _Ctx {
  _Ctx(this.canvas, this.t, this.time)
      : sky = switch (time) {
          SceneTime.day => _Sky.day,
          SceneTime.sunset => _Sky.sunset,
          SceneTime.night => _Sky.night,
        };

  final Canvas canvas;

  /// Seconds into the loop.
  final double t;
  final SceneTime time;
  final _Sky sky;

  bool get night => time == SceneTime.night;
  bool get day => time == SceneTime.day;

  static const _dusk = Color(0xFF3E2638);
  static const _dark = Color(0xFF1A2244);
  static const lamp = Color(0xFFFFCF6E);

  Paint fill(Color c) => Paint()..color = c;

  /// A building colour in this light: itself by day, dusky at sunset,
  /// dark at night.
  Color shade(Color c) => switch (time) {
        SceneTime.day => c,
        SceneTime.sunset => Color.lerp(c, _dusk, 0.55)!,
        SceneTime.night => Color.lerp(c, _dark, 0.72)!,
      };

  /// A landmark colour: like [shade], but floodlit warm at night.
  Color flood(Color c) => switch (time) {
        SceneTime.day => c,
        SceneTime.sunset => Color.lerp(c, _dusk, 0.45)!,
        SceneTime.night => Color.lerp(c, const Color(0xFFE0A85A), 0.5)!,
      };

  /// A window: dim by day, lit (sometimes) after dark.
  Color window(int i, Color dayColor) {
    if (day) return dayColor;
    final on = math.sin(t * 0.3 + i * 2.3) > -0.2;
    return on ? lamp : shade(dayColor);
  }
}

/// Places a landmark: base centre [b], height [th]; dx and dy are in
/// units of [th], dy up.
class _L {
  const _L(this.b, this.th);

  final Offset b;
  final double th;

  Offset o(double dx, double dy) => Offset(b.dx + dx * th, b.dy - dy * th);

  Rect r(double left, double bottom, double right, double top) => Rect.fromLTRB(
      b.dx + left * th, b.dy - top * th, b.dx + right * th, b.dy - bottom * th);

  Path poly(List<(double, double)> pts) {
    final p = Path();
    for (final (i, (x, y)) in pts.indexed) {
      final q = o(x, y);
      if (i == 0) {
        p.moveTo(q.dx, q.dy);
      } else {
        p.lineTo(q.dx, q.dy);
      }
    }
    return p..close();
  }

  double s(double v) => v * th;
}

abstract class _Landmark {
  const _Landmark();

  /// Height as a share of the picture's height.
  double get height;

  /// Width as a share of its height (to fit square pictures).
  double get aspect;

  /// Free space left and right of the base centre, in units of height.
  (double, double) get clear => (aspect / 2 + 0.1, aspect / 2 + 0.1);

  /// Where the base sits horizontally on wide pictures.
  double get wideX => 0.6;

  _Ground get ground;
  _Houses get houses;

  /// Whether a row of trees stands at the landmark's feet, and its colour
  /// (null: the usual green).
  bool get trees => true;
  Color? treeColor(_Ctx c) => null;

  /// Something crossing the square (bus, tram, scooter), if any.
  _Vehicle? get vehicle => null;

  /// Extras far behind the houses (a TV tower, mountains, cranes).
  void paintFar(_Ctx c, Size size, double horizon) {}

  void paint(_Ctx c, _L l);
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.landmark, this.t, this.time);

  final _Landmark landmark;
  final double t;
  final SceneTime time;

  @override
  void paint(Canvas canvas, Size size) {
    final c = _Ctx(canvas, t, time);
    final w = size.width, h = size.height;
    canvas.clipRect(Offset.zero & size);
    final horizon = h * 0.8;

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: c.sky.sky,
        ).createShader(Offset.zero & size),
    );
    if (c.night) _stars(c, size);
    _sunOrMoon(c, size);
    _clouds(c, size);

    final th = math.min(h * landmark.height, w * 0.86 / landmark.aspect);
    final cx = w > h * 1.2 ? w * landmark.wideX : w * 0.5;
    final l = _L(Offset(cx, horizon - h * 0.02), th);

    landmark.paintFar(c, size, horizon);
    _farSkyline(c, size, horizon);
    landmark.paint(c, l);
    _trees(c, size, horizon, l);
    _houses(c, size, horizon, l);
    if (landmark.ground == _Ground.water) {
      _water(c, size, horizon);
      _reflection(c, size, horizon, l);
      _boat(c, size, horizon);
    } else {
      _square(c, size, horizon);
    }
    if (!c.night) _birds(c, size);
  }

  void _stars(_Ctx c, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height * 0.55;
      final phase = rnd.nextDouble() * math.pi * 2;
      final tw = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 1.7 + phase));
      c.canvas.drawCircle(Offset(x, y), 0.6 + rnd.nextDouble() * 0.9,
          c.fill(Colors.white.withValues(alpha: 0.75 * tw)));
    }
  }

  void _sunOrMoon(_Ctx c, Size size) {
    final w = size.width, h = size.height;
    final (o, r) = switch (time) {
      SceneTime.day => (Offset(w * 0.2, h * 0.2), h * 0.08),
      SceneTime.sunset => (Offset(w * 0.24, h * 0.66), h * 0.15),
      SceneTime.night => (Offset(w * 0.16, h * 0.2), h * 0.065),
    };
    final pulse = 1 + 0.06 * math.sin(t * 1.2);
    c.canvas.drawCircle(
      o,
      r * 3.2 * pulse,
      Paint()
        ..shader = RadialGradient(colors: [
          c.sky.glow.withValues(alpha: c.night ? 0.25 : 0.55),
          c.sky.glow.withValues(alpha: 0),
        ]).createShader(Rect.fromCircle(center: o, radius: r * 3.2 * pulse)),
    );
    switch (time) {
      case SceneTime.day:
        c.canvas.drawCircle(o, r, c.fill(const Color(0xFFFFE36E)));
      case SceneTime.sunset:
        c.canvas.drawCircle(o, r, c.fill(const Color(0xFFFFA24D)));
      case SceneTime.night:
        c.canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(Rect.fromCircle(center: o, radius: r)),
            Path()
              ..addOval(Rect.fromCircle(
                  center: o + Offset(r * 0.45, -r * 0.2), radius: r * 0.85)),
          ),
          c.fill(const Color(0xFFFFF1C9)),
        );
    }
  }

  void _clouds(_Ctx c, Size size) {
    final w = size.width, h = size.height;
    const clouds = [
      (0.16, 1.0, 4.0, 0.1),
      (0.32, 0.7, 6.5, 0.55),
      (0.1, 0.55, 3.0, 0.8),
    ];
    final alpha = c.night ? 0.55 : 0.92;
    for (final (y, s, speed, off) in clouds) {
      final cw = h * 0.42 * s;
      final span = w + cw * 2;
      final x = (off * span + t * speed * h / 232) % span - cw;
      final paint = c.fill(c.sky.cloud.withValues(alpha: alpha));
      final o = Offset(x, h * y);
      c.canvas.drawRRect(
        RRect.fromLTRBR(o.dx, o.dy, o.dx + cw, o.dy + cw * 0.22,
            Radius.circular(cw * 0.11)),
        paint,
      );
      c.canvas.drawCircle(o + Offset(cw * 0.32, cw * 0.02), cw * 0.16, paint);
      c.canvas.drawCircle(o + Offset(cw * 0.58, -cw * 0.02), cw * 0.21, paint);
    }
  }

  void _birds(_Ctx c, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint()
      ..color = c.day ? const Color(0xFF35505E) : const Color(0xFF3E2638)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, h * 0.007)
      ..strokeCap = StrokeCap.round;
    final run = (t % 30) / 30;
    final x0 = -w * 0.1 + run * w * 1.3;
    for (final (dx, dy, ph) in const [(0.0, 0.0, 0.0), (-0.07, 0.05, 1.3)]) {
      final x = x0 + dx * w;
      final y = h * (0.28 + dy) + math.sin(run * 12 + ph) * h * 0.012;
      final s = h * 0.03;
      final flap = math.sin(t * 9 + ph) * 0.6;
      c.canvas.drawPath(
        Path()
          ..moveTo(x - s, y - s * (0.3 + flap))
          ..quadraticBezierTo(x - s * 0.4, y - s * 0.4, x, y)
          ..quadraticBezierTo(
              x + s * 0.4, y - s * 0.4, x + s, y - s * (0.3 + flap)),
        paint,
      );
    }
  }

  void _farSkyline(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    final path = Path()..moveTo(0, horizon);
    final rnd = math.Random(11);
    var x = 0.0;
    while (x < w) {
      final bw = h * (0.06 + rnd.nextDouble() * 0.08);
      final bh = h * (0.08 + rnd.nextDouble() * 0.07);
      path
        ..lineTo(x, horizon - bh)
        ..lineTo(x + bw, horizon - bh);
      x += bw;
    }
    path
      ..lineTo(w, horizon)
      ..close();
    c.canvas.drawPath(path, c.fill(c.sky.far));
  }

  void _trees(_Ctx c, Size size, double horizon, _L l) {
    // A row of round tree tops around the landmark's feet.
    if (!landmark.trees) return;
    final h = size.height;
    final paint = c.fill(landmark.treeColor(c) ?? c.sky.trees);
    final r = h * 0.035;
    final (left, right) = landmark.clear;
    final from = l.b.dx - l.s(left) * 0.85;
    final to = l.b.dx + l.s(right) * 0.85;
    final n = math.max(2, ((to - from) / (r * 1.3)).floor());
    final step = (to - from) / n;
    for (var k = 0; k <= n; k++) {
      final bob = math.sin(t * 1.5 + k) * r * 0.06;
      c.canvas.drawCircle(
          Offset(from + k * step, horizon - r * 0.55 + bob), r, paint);
    }
    c.canvas
        .drawRect(Rect.fromLTRB(from, horizon - r * 0.6, to, horizon), paint);
  }

  void _houses(_Ctx c, Size size, double horizon, _L l) {
    final w = size.width, h = size.height;
    final style = landmark.houses;
    final rnd = math.Random(5);
    final (left, right) = landmark.clear;
    final clearFrom = l.b.dx - l.s(left);
    final clearTo = l.b.dx + l.s(right);
    final narrow = style.shape == _Roof.gable;
    var x = -h * 0.05;
    var i = 0;
    var k = 0;
    while (x < w) {
      final bw = h *
          (narrow
              ? 0.09 + rnd.nextDouble() * 0.04
              : 0.16 + rnd.nextDouble() * 0.08);
      final wallH = h *
          (style.shape == _Roof.low
              ? 0.06 + rnd.nextDouble() * 0.03
              : 0.07 + rnd.nextDouble() * 0.06);
      final wall = style.walls[k++ % style.walls.length];
      if (x + bw < clearFrom || x > clearTo) {
        final top = horizon - wallH;
        c.canvas.drawRect(
            Rect.fromLTRB(x, top, x + bw, horizon), c.fill(c.shade(wall)));
        final roof = c.fill(c.shade(style.roof));
        switch (style.shape) {
          case _Roof.mansard:
            final rh = h * 0.045;
            c.canvas.drawPath(
              Path()
                ..moveTo(x - h * 0.006, top)
                ..lineTo(x + h * 0.025, top - rh)
                ..lineTo(x + bw - h * 0.025, top - rh)
                ..lineTo(x + bw + h * 0.006, top)
                ..close(),
              roof,
            );
            for (final f in [0.3, 0.7]) {
              c.canvas.drawRect(
                  Rect.fromLTWH(
                      x + bw * f, top - rh - h * 0.025, h * 0.018, h * 0.03),
                  roof);
            }
          case _Roof.gable:
            c.canvas.drawPath(
              Path()
                ..moveTo(x - h * 0.004, top)
                ..lineTo(x + bw / 2, top - bw * 0.55)
                ..lineTo(x + bw + h * 0.004, top)
                ..close(),
              roof,
            );
          case _Roof.flat:
            c.canvas.drawRect(
                Rect.fromLTRB(
                    x - h * 0.004, top - h * 0.01, x + bw + h * 0.004, top),
                roof);
            c.canvas.drawRect(
                Rect.fromLTWH(
                    x + bw * 0.7, top - h * 0.03, h * 0.016, h * 0.02),
                roof);
          case _Roof.low:
            c.canvas.drawPath(
              Path()
                ..moveTo(x - h * 0.008, top)
                ..lineTo(x + bw / 2, top - h * 0.03)
                ..lineTo(x + bw + h * 0.008, top)
                ..close(),
              roof,
            );
        }
        final ww = h * 0.016;
        for (var wx = x + h * 0.02; wx < x + bw - h * 0.025; wx += h * 0.035) {
          for (final wy in [top + wallH * 0.2, top + wallH * 0.55]) {
            i++;
            c.canvas.drawRect(Rect.fromLTWH(wx, wy, ww, wallH * 0.22),
                c.fill(c.window(i, const Color(0xFF7D93A0))));
          }
        }
      }
      x += bw + (narrow ? 0 : h * 0.01);
    }
  }

  void _water(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    c.canvas.drawRect(Rect.fromLTRB(0, horizon, w, h), c.fill(c.sky.water));
    c.canvas.drawRect(Rect.fromLTRB(0, horizon, w, horizon + h * 0.012),
        c.fill(c.shade(const Color(0xFF6F8794)).withValues(alpha: 0.6)));
    final shine = Paint()
      ..strokeWidth = math.max(1, h * 0.008)
      ..strokeCap = StrokeCap.round;
    final rnd = math.Random(9);
    for (var k = 0; k < 9; k++) {
      final y = horizon + h * (0.04 + rnd.nextDouble() * 0.14);
      final len = h * (0.04 + rnd.nextDouble() * 0.06);
      final x = (rnd.nextDouble() * w + t * h * 0.03 * (k.isEven ? 1 : -1)) %
          (w + len);
      final a = 0.5 + 0.5 * math.sin(t * 2 + k);
      c.canvas.drawLine(Offset(x - len, y), Offset(x, y),
          shine..color = c.sky.shine.withValues(alpha: 0.6 * a));
    }
  }

  /// The landmark mirrored in the water, fading downwards and wobbling.
  void _reflection(_Ctx c, Size size, double horizon, _L l) {
    final w = size.width, h = size.height;
    final area = Rect.fromLTRB(0, horizon + h * 0.012, w, h);
    c.canvas.saveLayer(area, Paint());
    c.canvas.save();
    c.canvas.translate(l.b.dx, horizon);
    c.canvas.scale(1 + 0.01 * math.sin(t * 1.8), -0.9);
    c.canvas.translate(-l.b.dx, -horizon);
    landmark.paint(c, _L(Offset(l.b.dx, horizon), l.th));
    c.canvas.restore();
    c.canvas.drawRect(
      area,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: c.night ? 0.4 : 0.25),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(area),
    );
    c.canvas.restore();
  }

  void _boat(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    final run = (t % 40) / 40;
    final bw = h * 0.22;
    final x = w + bw - run * (w + bw * 2);
    final y = horizon + h * 0.1 + math.sin(t * 2.2) * h * 0.006;
    c.canvas.drawPath(
      Path()
        ..moveTo(x, y)
        ..lineTo(x + bw, y)
        ..lineTo(x + bw * 0.93, y + h * 0.035)
        ..lineTo(x + bw * 0.06, y + h * 0.035)
        ..close(),
      c.fill(c.night ? const Color(0xFF0E1530) : const Color(0xFF2F3E4A)),
    );
    c.canvas.drawRRect(
        RRect.fromLTRBR(x + bw * 0.12, y - h * 0.03, x + bw * 0.8, y,
            Radius.circular(h * 0.01)),
        c.fill(c.shade(const Color(0xFFF5F1E6))));
    for (var k = 0; k < 6; k++) {
      c.canvas.drawRect(
        Rect.fromLTWH(
            x + bw * (0.16 + k * 0.105), y - h * 0.022, bw * 0.07, h * 0.012),
        c.fill(c.day ? const Color(0xFF7FA8BE) : _Ctx.lamp),
      );
    }
    c.canvas.drawLine(
      Offset(x + bw * 1.02, y + h * 0.03),
      Offset(x + bw * 1.35, y + h * 0.03),
      Paint()
        ..color = c.sky.shine.withValues(alpha: 0.5)
        ..strokeWidth = math.max(1, h * 0.006)
        ..strokeCap = StrokeCap.round,
    );
  }

  /// A paved square with lanterns and something driving across.
  void _square(_Ctx c, Size size, double horizon) {
    final w = size.width, h = size.height;
    c.canvas.drawRect(Rect.fromLTRB(0, horizon, w, h), c.fill(c.sky.paving));
    final line = Paint()
      ..color = c.shade(const Color(0xFFC9BBA2)).withValues(alpha: 0.7)
      ..strokeWidth = math.max(0.8, h * 0.004);
    for (final y in [0.84, 0.9, 0.97]) {
      c.canvas.drawLine(Offset(0, h * y), Offset(w, h * y), line);
    }
    for (var k = -6; k <= 6; k++) {
      c.canvas.drawLine(Offset(w / 2 + k * h * 0.12, horizon),
          Offset(w / 2 + k * h * 0.3, h), line);
    }
    final v = landmark.vehicle;
    if (v != null) _drive(c, size, v);
    // Lanterns in front, glowing at night.
    for (var x = w * 0.08; x < w; x += w * 0.28) {
      final base = Offset(x, h * 0.99);
      final top = base - Offset(0, h * 0.14);
      c.canvas.drawLine(
          base,
          top,
          Paint()
            ..color = c.shade(const Color(0xFF2F3E4A))
            ..strokeWidth = math.max(1, h * 0.008));
      if (!c.day) {
        c.canvas.drawCircle(
          top,
          h * 0.06,
          Paint()
            ..shader = RadialGradient(colors: [
              _Ctx.lamp.withValues(alpha: 0.55),
              _Ctx.lamp.withValues(alpha: 0),
            ]).createShader(Rect.fromCircle(center: top, radius: h * 0.06)),
        );
      }
      c.canvas.drawCircle(
          top, h * 0.013, c.fill(c.day ? const Color(0xFF2F3E4A) : _Ctx.lamp));
    }
  }

  void _drive(_Ctx c, Size size, _Vehicle v) {
    final w = size.width, h = size.height;
    final run = (t % 24) / 24;
    final y = h * 0.92;
    switch (v.kind) {
      case _VehicleKind.bus || _VehicleKind.tram:
        final bw = h * 0.3, bh = h * 0.08;
        final x = -bw + run * (w + bw * 2);
        c.canvas.drawRRect(
            RRect.fromLTRBR(x, y - bh, x + bw, y, Radius.circular(h * 0.014)),
            c.fill(c.shade(v.color)));
        for (var k = 0; k < 5; k++) {
          c.canvas.drawRect(
            Rect.fromLTWH(x + bw * (0.06 + k * 0.18), y - bh * 0.82, bw * 0.13,
                bh * 0.36),
            c.fill(c.day ? const Color(0xFFBFDDEB) : _Ctx.lamp),
          );
        }
        if (v.kind == _VehicleKind.tram) {
          final p = Paint()
            ..color = c.shade(const Color(0xFF2F3E4A))
            ..strokeWidth = math.max(1, h * 0.005);
          c.canvas.drawLine(Offset(x + bw * 0.45, y - bh),
              Offset(x + bw * 0.55, y - bh - h * 0.04), p);
        } else {
          for (final f in [0.2, 0.8]) {
            c.canvas.drawCircle(Offset(x + bw * f, y), h * 0.016,
                c.fill(const Color(0xFF1E2228)));
          }
        }
      case _VehicleKind.scooter:
        final x = -h * 0.1 + run * (w + h * 0.2);
        final wheel = c.fill(const Color(0xFF1E2228));
        c.canvas.drawCircle(Offset(x, y), h * 0.014, wheel);
        c.canvas.drawCircle(Offset(x + h * 0.07, y), h * 0.014, wheel);
        c.canvas.drawRRect(
            RRect.fromLTRBR(x - h * 0.01, y - h * 0.035, x + h * 0.05,
                y - h * 0.008, Radius.circular(h * 0.012)),
            c.fill(c.shade(v.color)));
        c.canvas.drawLine(
            Offset(x + h * 0.06, y - h * 0.01),
            Offset(x + h * 0.065, y - h * 0.06),
            Paint()
              ..color = c.shade(v.color)
              ..strokeWidth = math.max(1, h * 0.008));
        c.canvas.drawRRect(
            RRect.fromLTRBR(x + h * 0.01, y - h * 0.075, x + h * 0.035,
                y - h * 0.03, Radius.circular(h * 0.01)),
            c.fill(c.shade(const Color(0xFF3B4A5A))));
        c.canvas.drawCircle(Offset(x + h * 0.024, y - h * 0.088), h * 0.013,
            c.fill(c.shade(const Color(0xFFE85A2A))));
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.t != t || old.time != time || old.landmark != landmark;
}
