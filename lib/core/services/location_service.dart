import 'package:geolocator/geolocator.dart';

/// Why there is no position. The places screens show a matching way out
/// (pick a city, allow location, retry) instead of a made-up location.
enum LocationProblem {
  /// Location services are off for the whole device.
  servicesOff,

  /// The user declined the permission; the system can still ask again.
  denied,

  /// Declined for good; only the app's settings can change it.
  deniedForever,

  /// Allowed, but no fix in time (indoors, simulator without a location).
  noFix,
}

class LocationUnavailable implements Exception {
  const LocationUnavailable(this.problem);

  final LocationProblem problem;

  @override
  String toString() => 'LocationUnavailable(${problem.name})';
}

class LocationService {
  Future<bool> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// The device's position. Throws [LocationUnavailable] with the reason
  /// when there is none.
  Future<Position> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationUnavailable(LocationProblem.servicesOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable(LocationProblem.deniedForever);
    }
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      throw const LocationUnavailable(LocationProblem.denied);
    }
    try {
      return await Geolocator.getCurrentPosition(
        // Without a limit this never returns when the device has no fix (or
        // a simulator has no location set), leaving the screens spinning.
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      throw const LocationUnavailable(LocationProblem.noFix);
    }
  }

  /// Positions while the app is in use (no background location), once the
  /// device has moved [distance] metres. Ask for permission first.
  Stream<Position> positions({int distance = 50}) =>
      Geolocator.getPositionStream(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distance,
        ),
      );

  /// Opens where [problem] can be fixed: the device's location settings
  /// when they are off, else the app's settings (permission).
  Future<void> openSettingsFor(LocationProblem problem) async {
    if (problem == LocationProblem.servicesOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
