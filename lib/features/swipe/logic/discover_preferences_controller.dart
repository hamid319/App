import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/models/interest.dart';
import '../../../common/utils/trip_days.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/services/preferences_service.dart';
import '../../../main_providers.dart';
import '../data/places_repository.dart';

/// What the solo Discover deck shows: where, how far around it, and which
/// kinds of places. Group sessions ignore this; their pool is fixed.
@immutable
class DiscoverPreferences {
  const DiscoverPreferences({
    this.city,
    this.interests = const {},
    this.radiusKm = defaultRadiusKm,
    this.followedTripId,
  });

  static const int defaultRadiusKm = 50;
  static const radiusOptions = [10, 25, 50, 100];

  /// Null means "near me" (GPS, or the dev default location).
  final PopularCity? city;
  final Set<Interest> interests;
  final int radiusKm;

  /// The trip whose city Discover last switched to on its own, so a city
  /// the user picks during that trip is not overridden again.
  final String? followedTripId;

  /// Number of filters that differ from the defaults, for the badge.
  int get activeFilterCount =>
      interests.length + (radiusKm == defaultRadiusKm ? 0 : 1);

  DiscoverPreferences copyWith({
    PopularCity? city,
    bool clearCity = false,
    Set<Interest>? interests,
    int? radiusKm,
    String? followedTripId,
  }) =>
      DiscoverPreferences(
        city: clearCity ? null : (city ?? this.city),
        interests: interests ?? this.interests,
        radiusKm: radiusKm ?? this.radiusKm,
        followedTripId: followedTripId ?? this.followedTripId,
      );

  Map<String, dynamic> toJson() => {
        'cityId': city?.id,
        'interests': [for (final i in interests) i.name],
        'radiusKm': radiusKm,
        if (followedTripId != null) 'followedTripId': followedTripId,
      };

  factory DiscoverPreferences.fromJson(Map<String, dynamic> json) {
    final radius = (json['radiusKm'] as num?)?.toInt();
    return DiscoverPreferences(
      city: PopularCity.byId(json['cityId'] as String?),
      interests: {
        for (final name in (json['interests'] as List? ?? const []))
          if (Interest.byName(name.toString()) case final i?) i,
      },
      radiusKm: radiusOptions.contains(radius) ? radius! : defaultRadiusKm,
      followedTripId: json['followedTripId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DiscoverPreferences &&
      other.city?.id == city?.id &&
      setEquals(other.interests, interests) &&
      other.radiusKm == radiusKm &&
      other.followedTripId == followedTripId;

  @override
  int get hashCode => Object.hash(
        city?.id,
        Object.hashAllUnordered(interests),
        radiusKm,
        followedTripId,
      );
}

/// The trip under way today and its curated city; null when there is none
/// or its city has no curated places.
final ongoingTripCityProvider =
    FutureProvider<({String groupId, PopularCity city})?>((ref) async {
  final trips = await ref.watch(myTripsProvider.future);
  final trip = ongoingTrip(trips, DateTime.now());
  final location = trip?.location;
  if (trip == null || location == null) return null;
  final city = PopularCity.byId(PlacesRepository.curatedCityId(location));
  return city == null ? null : (groupId: trip.groupId, city: city);
});

final discoverPreferencesProvider =
    AsyncNotifierProvider<DiscoverPreferencesController, DiscoverPreferences>(
  DiscoverPreferencesController.new,
);

class DiscoverPreferencesController extends AsyncNotifier<DiscoverPreferences> {
  @override
  Future<DiscoverPreferences> build() async {
    ref.watch(discoverPreferencesRevisionProvider);
    ref.listen(ongoingTripCityProvider, (_, next) {
      final trip = next.value;
      if (trip != null) followTrip(trip.groupId, trip.city);
    }, fireImmediately: true);
    try {
      final raw = await PreferencesService.getDiscoverPreferences();
      if (raw == null) return const DiscoverPreferences();
      return DiscoverPreferences.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('Could not restore discover preferences: $e');
      return const DiscoverPreferences();
    }
  }

  DiscoverPreferences get _current =>
      state.value ?? const DiscoverPreferences();

  Future<void> _save(DiscoverPreferences next) async {
    if (next == _current) return;
    state = AsyncData(next);
    await PreferencesService.setDiscoverPreferences(jsonEncode(next.toJson()));
  }

  /// [city] null switches back to "near me".
  Future<void> setCity(PopularCity? city) => _save(
        city == null
            ? _current.copyWith(clearCity: true)
            : _current.copyWith(city: city),
      );

  Future<void> setFilters({
    required Set<Interest> interests,
    required int radiusKm,
  }) =>
      _save(_current.copyWith(interests: interests, radiusKm: radiusKm));

  /// Switches Discover to [city] once per trip, when trip [groupId] is under
  /// way; a city picked afterwards stays.
  Future<void> followTrip(String groupId, PopularCity city) async {
    final current = await future;
    if (current.followedTripId == groupId) return;
    await _save(current.copyWith(city: city, followedTripId: groupId));
  }

  /// Clears interests and radius; keeps the chosen place.
  Future<void> resetFilters() => _save(
        _current.copyWith(
          interests: const {},
          radiusKm: DiscoverPreferences.defaultRadiusKm,
        ),
      );
}
