import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../common/widgets/brand_mark.dart';
import '../core/constants/colors.dart';
import '../core/constants/typography.dart';
import '../l10n/l10n.dart';

/// The animated start after the native splash: it opens on the same frame
/// (lime ground, the 192 pt sticker mark in the middle), then the mark hops
/// up and wiggles hello, the name and tagline come in, and it all fades into the
/// app, which loads underneath meanwhile. A tap skips it; with reduced
/// motion it holds still briefly and fades.
class LaunchIntro extends StatefulWidget {
  const LaunchIntro({super.key, required this.child});

  final Widget child;

  /// Off in widget tests that pump the whole app.
  static bool enabled = true;

  @override
  State<LaunchIntro> createState() => _LaunchIntroState();
}

class _LaunchIntroState extends State<LaunchIntro>
    with SingleTickerProviderStateMixin {
  static const _total = 2.9;
  static const _fadeFrom = 2.45;

  late final AnimationController _c;
  bool _done = !LaunchIntro.enabled;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2900),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) setState(() => _done = true);
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || _done) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      // Still frame, then straight to the fade.
      _c.value = 1.2 / _total;
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) _skip();
      });
    } else {
      _c.forward();
    }
  }

  void _skip() {
    if (_c.value * _total < _fadeFrom) _c.value = _fadeFrom / _total;
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _skip,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => _frame(context, _c.value * _total),
            ),
          ),
        ),
      ],
    );
  }

  Widget _frame(BuildContext context, double s) {
    final l10n = context.l10n;
    final out = _ease(_span(s, _fadeFrom, _total));
    final rise = Curves.easeInOutCubic.transform(_span(s, 0.3, 0.95));
    final name = Curves.easeOutCubic.transform(_span(s, 0.7, 1.25));
    final tag = Curves.easeOutCubic.transform(_span(s, 0.95, 1.5));
    final dots = _span(s, 1.2, 1.5);

    return Opacity(
      opacity: 1 - out,
      child: ColoredBox(
        color: BrandColors.lime,
        child: LayoutBuilder(builder: (context, box) {
          final c = box.biggest.center(Offset.zero);
          final duckCenter = c + Offset(0, -76 * rise);
          return Stack(
            children: [
              // Soft halo behind the duck.
              Positioned.fill(
                child: CustomPaint(
                  painter: _HaloPainter(duckCenter, rise, s),
                ),
              ),
              Positioned(
                left: duckCenter.dx - 96,
                top: duckCenter.dy - 96,
                width: 192,
                height: 192,
                child: Transform.scale(
                  scale: (1 + 0.22 * rise) * (1 + 0.08 * out),
                  child:
                      _hop(s, const CustomPaint(painter: BrandMarkPainter())),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: c.dy + 66,
                child: Column(
                  children: [
                    Opacity(
                      opacity: name,
                      child: Transform.translate(
                        offset: Offset(0, 14 * (1 - name)),
                        child: Text(
                          l10n.appBrandName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTypography.displayFamily,
                            fontSize: 40,
                            height: 1.1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            color: BrandColors.forest,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Opacity(
                      opacity: tag,
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - tag)),
                        child: Text(
                          l10n.launchTagline,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: BrandColors.forest.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Opacity(opacity: dots, child: _Footsteps(seconds: s)),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  /// Still at first (the native splash frame), then a hop with a squash on
  /// take-off and landing, then a small hello wiggle now and then.
  Widget _hop(double s, Widget mark) {
    final hop = _span(s, 0.3, 0.95);
    final air = math.sin(math.pi * hop);
    // Squash before take-off and after landing.
    final crouch = hop < 0.18
        ? math.sin(math.pi * hop / 0.18)
        : _span(s, 0.95, 1.15) > 0 && _span(s, 0.95, 1.15) < 1
            ? math.sin(math.pi * _span(s, 0.95, 1.15))
            : 0.0;
    final w = _span(s, 1.2, 2.2);
    final wiggle = 0.09 * math.sin(w * math.pi * 4) * math.sin(w * math.pi);
    return Transform.translate(
      offset: Offset(0, -18 * air),
      child: Transform.rotate(
        angle: wiggle,
        alignment: Alignment.bottomCenter,
        child: Transform(
          alignment: Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(
              1 + 0.08 * crouch, 1 - 0.1 * crouch + 0.04 * air, 1),
          child: mark,
        ),
      ),
    );
  }
}

double _span(double t, double a, double b) => ((t - a) / (b - a)).clamp(0, 1);
double _ease(double t) => Curves.easeInCubic.transform(t);

class _HaloPainter extends CustomPainter {
  _HaloPainter(this.center, this.grow, this.seconds);

  final Offset center;
  final double grow, seconds;

  @override
  void paint(Canvas canvas, Size size) {
    if (grow <= 0) return;
    final pulse = 1 + 0.03 * math.sin(seconds * 2.4);
    canvas.drawCircle(
      center,
      150 * grow * pulse,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFF4F8B8).withValues(alpha: 0.9),
          const Color(0xFFF4F8B8).withValues(alpha: 0),
        ]).createShader(
            Rect.fromCircle(center: center, radius: 150 * grow * pulse)),
    );
  }

  @override
  bool shouldRepaint(covariant _HaloPainter old) =>
      old.center != center || old.grow != grow || old.seconds != seconds;
}

/// Three orange dots lighting up one after another, like steps.
class _Footsteps extends StatelessWidget {
  const _Footsteps({required this.seconds});

  final double seconds;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _dot((seconds * 2.2 - i * 0.28) % 1),
          ),
      ],
    );
  }

  Widget _dot(double phase) {
    final lit = math.max(0.0, math.sin(math.pi * phase.clamp(0, 0.6) / 0.6));
    return Transform.translate(
      offset: Offset(0, -4 * lit),
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(BrandColors.forest.withValues(alpha: 0.25),
              BrandColors.orange, lit),
        ),
      ),
    );
  }
}
