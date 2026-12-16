import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyOnboardingShown = 'onboarding_shown';
  static const String _keyGuestFavoriteHintShown = 'guest_favorite_hint_shown';
  static const String _keyLanguageCode = 'language_code';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyDiscoverPreferences = 'discover_preferences';
  static const String _keyPushEnabled = 'push_enabled';

  /// Trip push notifications on this device; on unless turned off.
  static Future<bool> isPushEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPushEnabled) ?? true;
  }

  static Future<void> setPushEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPushEnabled, enabled);
  }

  static Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingShown) ?? false;
  }

  static Future<void> setOnboardingShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingShown, true);
  }

  /// Whether the swipe deck's "how it works" hint was dismissed.
  static Future<bool> hasSeenSwipeHint() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('swipe_hint_seen') ?? false;
  }

  static Future<void> setSwipeHintSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('swipe_hint_seen', true);
  }

  /// Dev page: show the onboarding again on the next start.
  static Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyOnboardingShown);
  }

  /// Dev page: show the one-time tips (swipe, guest favourite) again.
  static Future<void> resetHints() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('swipe_hint_seen');
    await prefs.remove(_keyGuestFavoriteHintShown);
  }

  static Future<bool> hasSeenGuestFavoriteHint() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyGuestFavoriteHintShown) ?? false;
  }

  static Future<void> setGuestFavoriteHintShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyGuestFavoriteHintShown, true);
  }

  /// The language the user picked in the app, or null to follow the device.
  static Future<String?> getLanguageCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguageCode);
  }

  static Future<void> setLanguageCode(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_keyLanguageCode);
    } else {
      await prefs.setString(_keyLanguageCode, code);
    }
  }

  /// 'light', 'dark', or null to follow the device.
  static Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyThemeMode);
  }

  static Future<void> setThemeMode(String? mode) async {
    final prefs = await SharedPreferences.getInstance();
    if (mode == null) {
      await prefs.remove(_keyThemeMode);
    } else {
      await prefs.setString(_keyThemeMode, mode);
    }
  }

  /// Discover filters (place, interests, radius) as a JSON string.
  static Future<String?> getDiscoverPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDiscoverPreferences);
  }

  static Future<void> setDiscoverPreferences(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDiscoverPreferences, json);
  }

  /// Sets the Discover city chosen in onboarding and keeps the other
  /// Discover settings (interests, radius, followed trip). A null [cityId]
  /// changes nothing unless [clearIfNull] is true.
  static Future<void> setOnboardingCityId(
    String? cityId, {
    bool clearIfNull = false,
  }) async {
    if (cityId == null && !clearIfNull) return;
    Map<String, dynamic> stored = const {};
    final raw = await getDiscoverPreferences();
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) stored = decoded;
      } on FormatException {
        // Unreadable JSON: start from the defaults.
      }
    }
    final next = <String, dynamic>{
      'cityId': cityId,
      'interests': stored['interests'] is List ? stored['interests'] : const [],
      'radiusKm': stored['radiusKm'] is num ? stored['radiusKm'] : 50,
      if (stored['followedTripId'] is String)
        'followedTripId': stored['followedTripId'],
    };
    await setDiscoverPreferences(jsonEncode(next));
  }

  /// Passport stamps (city ids) whose stamping animation [uid] has seen.
  static Future<Set<String>> getSeenStamps(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('passport_seen_$uid') ?? const []).toSet();
  }

  static Future<void> setSeenStamps(String uid, Set<String> cityIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('passport_seen_$uid', cityIds.toList());
  }

  /// The user's home city (a PopularCity id), only stored on this device.
  static Future<String?> getHomeCityId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('home_city_id');
  }

  static Future<void> setHomeCityId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove('home_city_id');
    } else {
      await prefs.setString('home_city_id', id);
    }
  }

  /// When the home tip banner may show again (after a tip or "not now").
  static Future<DateTime?> getCityTipBannerPausedUntil() async {
    final prefs = await SharedPreferences.getInstance();
    final millis = prefs.getInt('city_tip_paused_until');
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  static Future<void> setCityTipBannerPausedUntil(DateTime until) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('city_tip_paused_until', until.millisecondsSinceEpoch);
  }

  /// Whether travel friends may see where the user travels; null until
  /// asked (POSSIBLE_ERRORS.md 10.2).
  static Future<bool?> getShareTravelStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('share_travel_status');
  }

  static Future<void> setShareTravelStatus(bool share) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('share_travel_status', share);
  }

  /// What was last written to `presence/{uid}` ('' = deleted), so the app
  /// writes only when something changed.
  static Future<String?> getPresenceSignature() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('presence_signature');
  }

  static Future<void> setPresenceSignature(String signature) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('presence_signature', signature);
  }

  /// Trips whose group sees where the user is (only while the trip runs).
  static Future<Set<String>> getSharedLocationTrips() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('location_trips') ?? const []).toSet();
  }

  static Future<void> setSharedLocationTrips(Set<String> groupIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('location_trips', groupIds.toList());
  }
}
