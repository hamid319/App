import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

/// Whether the Mapbox map has a public access token, and hands it to the
/// SDK. The token comes from the git-ignored ios/Flutter/Secrets.xcconfig
/// (via Info.plist, read by AppDelegate over a channel) or
/// android/local.properties (a string resource the Android SDK reads
/// itself, and MainActivity hands out over the same channel). Never put the
/// token in Dart code.
class MapsAvailability {
  static const _channel = MethodChannel('outwego/maps');

  Future<bool> isConfigured() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return true;
    final token = await accessToken();
    if (token == null) return false;
    MapboxOptions.setAccessToken(token);
    return true;
  }

  /// The public (`pk.`) token, for Mapbox web APIs such as Directions;
  /// null when it is not set up.
  static Future<String?> accessToken() async {
    if (kIsWeb) return null;
    try {
      final token = await _channel.invokeMethod<String>('accessToken');
      return token == null || token.isEmpty ? null : token;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
