import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import 'duck_3d_model.dart';

/// What the duck is doing: one per in-app moment of the Out We Go design.
enum DuckMood {
  /// Breathes, blinks and looks around (home, trips tab).
  idle,

  /// Waves a wing (a friend joined, packing done).
  wave,

  /// Hops with joy and squashes on landing (a match).
  hop,

  /// Dozes with closed eyes, Zs floating up (empty or offline).
  sleep,
}

/// The duck at rest: the 3D model of the profile, with
/// backpack and mattress, turned almost toward the viewer.
DuckPose duckLogoPose() => DuckPose()
  ..yaw = -1.1
  ..lid = 0.1;

/// The level the moments show: backpack and mattress.
const duckLogoLevel = 2;

/// The Out We Go duck (the same 3D model as in the profile), animated per
/// [mood]. Respects the system's reduce-motion setting (then it stands
/// still).
class DuckMoment extends StatefulWidget {
  const DuckMoment({
    super.key,
    required this.mood,
    this.size = 120,
    this.onDark = false,
  });

  final DuckMood mood;
  final double size;

  /// On a forest-green ground: the Zs turn cream.
  final bool onDark;

  @override
  State<DuckMoment> createState() => _DuckMomentState();
}

class _DuckMomentState extends State<DuckMoment>
    with SingleTickerProviderStateMixin {
  // A long linear clock; each animation takes the time modulo its period.
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(hours: 1),
  );
  final _renderer = DuckRenderer();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _clock,
          builder: (_, __) => CustomPaint(
            painter: _MomentPainter(
              renderer: _renderer,
              mood: widget.mood,
              seconds: still ? 0 : _clock.value * 3600,
              onDark: widget.onDark,
              still: still,
            ),
          ),
        ),
      ),
    );
  }
}

/// The pose of [mood] at [seconds]; [still] gives a calm frame.
DuckPose duckMomentPose(DuckMood mood, double seconds, {bool still = false}) {
  final p = duckLogoPose();
  if (mood == DuckMood.sleep) {
    p
      // Fully shut at 0.85; the lid wraps around past that.
      ..lid = 0.85
      ..headPitch = 0.18
      ..headRoll = 0.12
      ..breathe = still ? 0 : math.sin(2 * math.pi * seconds / 4);
    return p;
  }
  if (still) return p;

  double phase(double period) => (seconds % period) / period;
  final s = seconds;

  // Shared life: breath, blink, a slow look around, a tail wag.
  p
    ..breathe = math.sin(2 * math.pi * s / 3.4)
    ..headYaw = 0.14 * math.sin(2 * math.pi * s / 7)
    ..eyeX = 0.35 * math.sin(2 * math.pi * s / 7)
    ..tail = 0.25 * math.sin(2 * math.pi * s / 1.8);
  final blink = phase(4.2);
  if (blink > 0.94) {
    p.lid = 0.85 - ((blink - 0.97).abs() / 0.03).clamp(0, 1) * 0.75;
  }

  switch (mood) {
    case DuckMood.idle:
    case DuckMood.sleep:
      break;
    case DuckMood.wave:
      // Waves for 1.6 s, rests for 1 s.
      final t = phase(2.6);
      final up = t < 0.62 ? math.sin(math.pi * t / 0.62) : 0.0;
      p
        ..wave = up * (2.1 + 0.35 * math.sin(2 * math.pi * s * 2.2))
        ..wingR = 0.45 * up
        ..headRoll = -0.18 * up
        ..lean = -0.06 * up
        ..brow = 0.7 * up
        ..bill = 0.3 * up;
    case DuckMood.hop:
      // Crouch, jump, land with a squash, short rest.
      final t = phase(1.3);
      final air =
          t > 0.12 && t < 0.62 ? math.sin(math.pi * (t - 0.12) / 0.5) : 0.0;
      final crouch = t < 0.12 ? math.sin(math.pi * t / 0.12) : 0.0;
      final land =
          t > 0.62 && t < 0.8 ? math.sin(math.pi * (t - 0.62) / 0.18) : 0.0;
      p
        ..hop = 18 * air
        ..squash = 1 - 0.1 * crouch - 0.12 * land + 0.06 * air
        ..wingL = 0.9 * air
        ..wingR = 0.9 * air
        ..swing = 0.5 * air
        ..bill = 0.5 * air
        ..footL = 4 * air
        ..footR = 4 * air;
  }
  return p;
}

class _MomentPainter extends CustomPainter {
  _MomentPainter({
    required this.renderer,
    required this.mood,
    required this.seconds,
    required this.onDark,
    required this.still,
  });

  final DuckRenderer renderer;
  final DuckMood mood;
  final double seconds;
  final bool onDark;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    renderer.paint(canvas, size, duckMomentPose(mood, seconds, still: still),
        level: duckLogoLevel, extras: const {}, stickers: const []);
    if (mood != DuckMood.sleep) return;

    // Three Zs floating up one after another, beside the head.
    final unit = size.shortestSide / 220;
    final zColor = onDark ? const Color(0xFFFFFDF7) : BrandColors.forest;
    for (final (x, fontSize, delay) in const [
      (150.0, 22.0, 0.0),
      (162.0, 18.0, 1.2),
      (172.0, 14.0, 2.4)
    ]) {
      final t = ((seconds + 3.6 - delay) % 3.6) / 3.6;
      final opacity = still ? 1.0 : (t < .2 ? t / .2 : 1 - (t - .2) / .8);
      final rise = still ? 0.0 : Curves.easeOut.transform(t);
      final painter = TextPainter(
        text: TextSpan(
          text: 'z',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: fontSize * unit,
            color: zColor.withValues(alpha: opacity.clamp(0, 1)),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas,
          Offset((x + 14 * rise) * unit, (40 - 34 * rise - fontSize) * unit));
    }
  }

  @override
  bool shouldRepaint(_MomentPainter old) =>
      old.seconds != seconds ||
      old.mood != mood ||
      old.onDark != onDark ||
      old.still != still;
}
