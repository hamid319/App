import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';

/// The Out We Go logo mark, "Sticker": the flat duck face from the front
/// (green head, tuft, two eyes, orange bill) with a cream sticker edge and a
/// soft shadow. The 3D duck stays the mascot inside the app ([DuckMoment]).
///
/// One painter for the in-app logo and the generated app icon, splash and
/// web icon PNGs (`tool/brand_assets_test.dart`).
class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({
    this.background,
    this.cornerRadius = 0,
    this.contentScale = 1,
  });

  /// Tile fill; null leaves the ground transparent.
  final Color? background;

  /// Tile corner radius as a fraction of the side (0.225 ≈ iOS icon).
  final double cornerRadius;

  /// Shrinks the mark around the centre, e.g. for adaptive icon safe zones.
  final double contentScale;

  static const _head = Rect.fromLTRB(0.11, 0.17, 0.89, 0.91);
  static const _cream = Color(0xFFFFFDF7);
  static const _brown = Color(0xFF4A2C1A);
  static const _pupil = Color(0xFF1A0F08);
  static const _billDark = Color(0xFFD9440F);

  static Paint _fill(Color c) => Paint()..color = c;

  static Path _tuft() => Path()
    ..moveTo(0.46, 0.2)
    ..quadraticBezierTo(0.46, 0.07, 0.59, 0.06)
    ..quadraticBezierTo(0.53, 0.11, 0.55, 0.2)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);

    final ground = background;
    if (ground != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, side, side),
          Radius.circular(side * cornerRadius),
        ),
        _fill(ground),
      );
    }

    // Draw on a unit square; the face sits a little small so the sticker
    // edge and its shadow fit, nudged down for the tuft.
    canvas.scale(side);
    canvas.translate(0.5, 0.5);
    canvas.scale(contentScale);
    canvas.translate(-0.5, -0.5);
    canvas.translate(0.5, 0.52);
    canvas.scale(0.86);
    canvas.translate(-0.5, -0.52);

    _stickerEdge(canvas);
    canvas.drawPath(_tuft(), _fill(BrandColors.forestDeep));
    canvas.drawOval(_head, _fill(BrandColors.forest));
    _eye(canvas, const Offset(0.365, 0.5), 0.6);
    _eye(canvas, const Offset(0.635, 0.5), -0.6);
    _bill(canvas, const Offset(0.5, 0.7), 0.36);

    canvas.restore();
  }

  void _stickerEdge(Canvas canvas) {
    final shape = Path()
      ..addOval(_head)
      ..addPath(_tuft(), Offset.zero);
    final shadow = shape.shift(const Offset(0.012, 0.03));
    final soft = Paint()
      ..color = BrandColors.forestDeep.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.012)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.07
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(shadow, soft);
    canvas.drawPath(shadow, Paint.from(soft)..style = PaintingStyle.fill);
    canvas.drawPath(
      shape,
      Paint()
        ..color = _cream
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.07
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// A flat cartoon eye: white, pupil looking slightly inwards, glint.
  void _eye(Canvas canvas, Offset c, double look) {
    const r = 0.115;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 1.7, height: r * 2),
      _fill(_cream),
    );
    final pupil = c + Offset(look * r * 0.22, r * 0.18);
    canvas.drawCircle(pupil, r * 0.58, _fill(_brown));
    canvas.drawCircle(pupil, r * 0.35, _fill(_pupil));
    canvas.drawCircle(pupil + const Offset(-r * 0.2, -r * 0.24), r * 0.17,
        _fill(Colors.white));
  }

  /// A flat duck bill seen from the front, centred on [c].
  void _bill(Canvas canvas, Offset c, double w) {
    final h = w * 0.42;
    final top = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: w, height: h),
        Radius.circular(h / 2));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: c + Offset(0, h * 0.42), width: w * 0.72, height: h * 0.7),
        Radius.circular(h * 0.35),
      ),
      _fill(_billDark),
    );
    canvas.drawRRect(
        top.shift(Offset(0, -h * 0.06)), _fill(BrandColors.orange));
    for (final dx in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
            center: c + Offset(dx * w * 0.13, -h * 0.12),
            width: w * 0.05,
            height: w * 0.035),
        _fill(_billDark),
      );
    }
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.background != background ||
      old.cornerRadius != cornerRadius ||
      old.contentScale != contentScale;
}

/// The logo mark as an app-icon tile on the lime ground.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(
        painter: BrandMarkPainter(
          background: BrandColors.lime,
          cornerRadius: 0.225,
        ),
      ),
    );
  }
}
