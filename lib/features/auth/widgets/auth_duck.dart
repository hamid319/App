import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../common/widgets/duck_3d_model.dart';
import '../../../common/widgets/duck_moment.dart';

/// A short greeting on entry, on form changes and when tapped.
class AuthDuck extends StatefulWidget {
  const AuthDuck(
      {super.key,
      required this.mood,
      this.private = false,
      this.passport = false});
  final DuckMood mood;
  final bool private, passport;
  @override
  State<AuthDuck> createState() => _AuthDuckState();
}

class _AuthDuckState extends State<AuthDuck>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1650));
  final renderer = DuckRenderer();
  bool? reduced;

  void greet() {
    if (reduced == true || widget.private) {
      clock.stop();
      clock.value = 0;
    } else {
      clock.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final value = MediaQuery.disableAnimationsOf(context);
    if (value != reduced) {
      reduced = value;
      greet();
    }
  }

  @override
  void didUpdateWidget(AuthDuck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood || oldWidget.private != widget.private) {
      greet();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
      child: GestureDetector(
          onTap: greet,
          behavior: HitTestBehavior.opaque,
          child: RepaintBoundary(
              child: AnimatedBuilder(
                  animation: clock,
                  builder: (_, __) => CustomPaint(
                      size: const Size.square(128),
                      painter: _DuckPainter(
                          renderer, widget, clock.value, reduced!))))));
}

class _DuckPainter extends CustomPainter {
  _DuckPainter(this.renderer, this.duck, this.t, this.still);
  final DuckRenderer renderer;
  final AuthDuck duck;
  final double t;
  final bool still;
  @override
  void paint(Canvas canvas, Size size) {
    final pose = duckMomentPose(
        duck.mood, t * (duck.mood == DuckMood.hop ? 1.3 : 1.65),
        still: still);
    if (duck.private) {
      pose
        ..lid = .85
        ..yaw = -math.pi / 2
        ..coverEyes = true;
    } else if (duck.mood == DuckMood.idle) {
      pose.headRoll = .24 * math.sin(math.pi * t);
    } else if (duck.mood == DuckMood.wave) {
      // Keep the greeting recognizable after the animation settles.
      pose.wave = math.max(pose.wave, 1.65);
      pose.wingR = math.max(pose.wingR, .32);
      pose.headRoll -= .08;
    } else if (duck.passport) {
      pose
        ..headRoll = .14
        ..bill = .24;
    }
    canvas.save();
    canvas.translate(size.width, 0);
    canvas.scale(-1, 1);
    renderer.paint(canvas, size, pose,
        level: duckLogoLevel, extras: const {}, stickers: const []);
    canvas.restore();
    if (!duck.passport || duck.private) return;
    canvas.save();
    canvas.scale(size.width / 128);
    canvas.translate(47, 86 - pose.hop * .58);
    canvas.rotate(-.25);
    final cover = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -15, 22, 30), const Radius.circular(3));
    canvas.drawShadow(Path()..addRRect(cover), Colors.black, 2, false);
    canvas.drawRRect(cover, Paint()..color = const Color(0xff782b40));
    final gold = Paint()
      ..color = const Color(0xffffd78a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(const Offset(0, -2), 6, gold);
    canvas.drawOval(const Rect.fromLTWH(-2.6, -8, 5.2, 12), gold);
    canvas.drawLine(const Offset(-6, -2), const Offset(6, -2), gold);
    canvas.drawLine(
        const Offset(-5, 9), const Offset(5, 9), gold..strokeWidth = 2);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DuckPainter old) =>
      old.t != t ||
      old.duck.mood != duck.mood ||
      old.duck.private != duck.private ||
      old.duck.passport != duck.passport ||
      old.still != still;
}
