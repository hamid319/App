import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../config/app_config.dart';
import 'maps_availability.dart';

/// A point on the map, longitude first as in GeoJSON.
typedef LngLat = ({double lng, double lat});

/// Walking route through a day's stops, from Mapbox Directions.
///
/// Costs one request per new set of stops: the answer is kept on the device
/// for 30 days (keyed by the stops, not by the token), so reopening a day,
/// switching days back and forth or opening the map offline costs nothing.
/// Mapbox counts Directions requests against the account's free tier.
class WalkingRouteService {
  WalkingRouteService({CacheManager? cache, Future<String?> Function()? token})
      : _customCache = cache,
        _token = token ?? MapsAvailability.accessToken;

  final CacheManager? _customCache;

  /// Opened on first use: creating it touches the file system.
  CacheManager get _cache => _customCache ?? _routeCache;
  final Future<String?> Function() _token;

  /// Mapbox allows up to 25 waypoints per walking request.
  static const maxStops = 25;

  /// The route's line from the first to the last stop, or null when there is
  /// no token, no connection without a cached route, too many stops, or no
  /// route. Callers then draw straight lines between the stops.
  Future<List<LngLat>?> route(List<LngLat> stops) async {
    if (stops.length < 2 || stops.length > maxStops) return null;
    final key = 'walk:${routeKey(stops)}';
    try {
      final cached = await _cache.getFileFromCache(key);
      if (cached != null) {
        return parseRoute(await cached.file.readAsString());
      }
      final token = await _token();
      if (token == null) return null;
      final url = '${AppConfig.mapboxWalkingDirectionsUrl}/${routeKey(stops)}'
          '?geometries=geojson&overview=full&access_token=$token';
      final file = await _cache.getSingleFile(url, key: key);
      return parseRoute(await file.readAsString());
    } catch (e) {
      debugPrint('Walking route failed: $e');
      return null;
    }
  }

  /// Stops as Mapbox writes them in the URL: `lng,lat;lng,lat`, rounded to
  /// about a metre so the same plan always gives the same cache key.
  @visibleForTesting
  static String routeKey(List<LngLat> stops) => [
        for (final s in stops)
          '${s.lng.toStringAsFixed(5)},${s.lat.toStringAsFixed(5)}',
      ].join(';');

  /// The first route's coordinates from a Directions answer, or null.
  @visibleForTesting
  static List<LngLat>? parseRoute(String body) {
    final json = jsonDecode(body);
    if (json is! Map || json['code'] != 'Ok') return null;
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) return null;
    final coords = (routes.first as Map)['geometry']?['coordinates'];
    if (coords is! List || coords.length < 2) return null;
    return [
      for (final c in coords)
        (lng: (c[0] as num).toDouble(), lat: (c[1] as num).toDouble()),
    ];
  }
}

final _routeCache = CacheManager(Config(
  'walkingRoutes',
  stalePeriod: const Duration(days: 30),
  maxNrOfCacheObjects: 300,
));
