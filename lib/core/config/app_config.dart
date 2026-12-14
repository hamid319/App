class AppConfig {
  static const String appName = 'Out We Go';

  /// Web invite page (Firebase Hosting site `travelapp-31255`, web_invite/,
  /// custom domain join.outwego.de). Friends open `$inviteBaseUrl/<CODE>`
  /// and join without the app. Older links on travelapp-31255.web.app/join/
  /// keep working.
  static const String inviteBaseUrl = 'https://join.outwego.de';

  /// Full privacy policy on outwego.de (Firebase Hosting site `outwego`,
  /// web_site/public). Settings → Privacy links to it.
  static const String privacyPolicyUrlDe = 'https://outwego.de/datenschutz';
  static const String privacyPolicyUrlEn = 'https://outwego.de/privacy';

  /// Terms of use on outwego.de: what may be posted (reviews, journal,
  /// photos) and what happens on a violation. Sign-up agrees to them.
  static const String termsUrlDe = 'https://outwego.de/nutzungsbedingungen';
  static const String termsUrlEn = 'https://outwego.de/terms';

  /// Google Translate's photo mode (menus, labels); the phrasebook adds the
  /// target language as `tl`. On phones it can hand over to the app.
  static const String photoTranslateUrl =
      'https://translate.google.com/?sl=auto&op=images';

  /// Mapbox Directions for the walking route between a day's stops
  /// (`<lng,lat;lng,lat…>?access_token=…`). Up to 25 stops per request.
  static const String mapboxWalkingDirectionsUrl =
      'https://api.mapbox.com/directions/v5/mapbox/walking';

  /// Credit link for places from Overture Maps (place detail sources).
  static const String overtureAttributionUrl =
      'https://docs.overturemaps.org/attribution/';

  // Firestore's on-device cache (persistence is on by default on mobile).
  // Trips, wishlists, day plans and costs are read from it offline and
  // writes wait in it until the connection is back. 100 MB keeps a few
  // weeks of browsing; the SDK evicts least recently used documents.
  static const int firestoreCacheBytes = 100 * 1024 * 1024;

  // Places a trip's pool loads from its city.
  static const int maxPlacesLimit = 20;

  // Places in a trip's group swipe deck: the city's best-known sights.
  static const int groupDeckSize = 60;

  // How close to a trip's city (its centre) a passport check-in counts.
  static const double checkInRadiusKm = 40;

  // Define other global app configuration constants here
  // e.g., timeouts, max limits, default settings
}
