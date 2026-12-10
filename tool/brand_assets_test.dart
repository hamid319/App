// Renders the logo PNGs used for the app icons and the native splash screen.
//
//   flutter test tool/brand_assets_test.dart
//   dart run flutter_launcher_icons
//   dart run flutter_native_splash:create
//
// Lives outside test/ so the normal test run does not rewrite the assets.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/widgets/brand_mark.dart';
import 'package:outwego/core/constants/colors.dart';

Future<void> _render(String name, int px, CustomPainter painter) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  painter.paint(canvas, Size.square(px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(name.contains('/') ? name : 'assets/branding/$name');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

void main() {
  test('render brand assets', () async {
    // Full-bleed icon on the sky ground; iOS and Android round the corners.
    await _render(
      'app_icon.png',
      1024,
      const BrandMarkPainter(background: BrandColors.lime),
    );
    // Android adaptive icon foreground: the mark inside the 66 % safe zone.
    await _render(
      'app_icon_foreground.png',
      1024,
      const BrandMarkPainter(contentScale: 0.66),
    );
    // Splash on the sky ground (iOS, Android < 12): shown at 1/4 size.
    await _render(
      'splash_mark.png',
      768,
      const BrandMarkPainter(),
    );
    // Android 12+ splash icon: must fit the 768 px circle of a 1152 px image.
    await _render(
      'splash_android12.png',
      1152,
      const BrandMarkPainter(contentScale: 0.7),
    );

    // Website and invite page icons (deployed with Firebase Hosting).
    const tile = BrandMarkPainter(
      background: BrandColors.lime,
      cornerRadius: 0.225,
    );
    await _render('web_site/public/icon.png', 256, tile);
    await _render('web_invite/public/icon.png', 256, tile);
    await _render(
      'web_site/public/apple-touch-icon.png',
      180,
      const BrandMarkPainter(background: BrandColors.lime),
    );
  });
}
