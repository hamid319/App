import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../common/widgets/brand_mark.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';

/// Forest-green head of the sign-in screens: the logo mark, a title and
/// two waves. Changing [side] (0 login, 1 register) lets the waves flow and
/// the mark hop across instead of swapping pages; with reduced motion it
/// jumps.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.side = 0,
    this.mark,
    this.actions,
  });

  final String title;
  final String subtitle;
  final double side;

  /// Replaces the logo mark at the top right, e.g. the duck on guest gates.
  final Widget? mark;

  /// Buttons at the top right, e.g. settings.
  final List<Widget>? actions;

  /// Room under the text for the waves.
  static const waveHeight = 60.0;

  /// One timing for the head, its waves and the form below.
  static const duration = Duration(milliseconds: 360);
  static const curve = Curves.easeInOutCubic;

  /// How far the form sheet reaches up over the waves.
  static const sheetOverlap = 24.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    // At the largest text sizes a smaller style keeps words whole, as on
    // the Discover heading.
    final titleStyle =
        MediaQuery.textScalerOf(context).scale(text.headlineMedium!.fontSize!) >
                50
            ? text.titleLarge
            : text.headlineMedium;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: side),
      duration: reduce ? Duration.zero : AuthHeader.duration,
      curve: AuthHeader.curve,
      builder: (context, t, child) => CustomPaint(
        painter: _WavesPainter(t),
        child: _content(context, t, reduce, titleStyle, text),
      ),
    );
  }

  Widget _content(BuildContext context, double t, bool reduce,
          TextStyle? titleStyle, TextTheme text) =>
      SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.screenEdge,
              AppSizes.space8, AppSizes.screenEdge, waveHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: IconButtonTheme(
                  data: IconButtonThemeData(
                    style: IconButton.styleFrom(
                        foregroundColor: AppPalette.onTabPage),
                  ),
                  child: Row(
                    children: [
                      if (Navigator.canPop(context))
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          color: AppPalette.onTabPage,
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                          onPressed: () => Navigator.maybePop(context),
                          icon: AppIcon(appBackIcon),
                        ),
                      const Spacer(),
                      ...?actions,
                    ],
                  ),
                ),
              ),
              LayoutBuilder(builder: (context, constraints) {
                final illustration = mark ??
                    const SizedBox.square(
                        dimension: 64,
                        child: CustomPaint(painter: BrandMarkPainter()));
                final copy = authResize(
                  context,
                  alignment: Alignment.topLeft,
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : AuthHeader.duration,
                    switchInCurve:
                        const Interval(0.4, 1, curve: Curves.easeOut),
                    switchOutCurve:
                        const Interval(0.6, 1, curve: Curves.easeIn),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, if (current != null) current],
                    ),
                    child: Column(
                      key: ValueKey(title),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style:
                              titleStyle?.copyWith(color: AppPalette.onTabPage),
                        ),
                        const SizedBox(height: AppSizes.space4),
                        Text(
                          subtitle,
                          style: text.bodyMedium
                              ?.copyWith(color: AppPalette.onTabPage),
                        ),
                      ],
                    ),
                  ),
                );
                if (constraints.maxWidth < 310 ||
                    MediaQuery.textScalerOf(context)
                            .scale(text.headlineMedium!.fontSize!) >
                        34) {
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                            alignment: Alignment.centerRight,
                            child: SizedBox.square(
                                dimension: 88, child: illustration)),
                        copy
                      ]);
                }
                return Row(children: [
                  Expanded(child: copy),
                  const SizedBox(width: AppSizes.space8),
                  SizedBox.square(
                      dimension: mark == null ? 64 : 116,
                      child: mark == null
                          ? illustration
                          : Transform.scale(scale: 1.13, child: illustration))
                ]);
              }),
            ],
          ),
        ),
      );
}

/// Forest ground with a deeper and a lime wave at the bottom; [t] moves
/// their crests while the head switches between login and register.
class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = BrandColors.forest);
    void wave(Color color, double base, double amp, double phase) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 4) {
        final a = x / size.width * 2 * math.pi + phase;
        path.lineTo(x, base + math.sin(a) * amp);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    final h = size.height;
    // Waves swell while the head moves, then settle.
    final swell = 1 + math.sin(math.pi * t) * 0.45;
    wave(BrandColors.forestLight, h - 43, 6 * swell, t * math.pi * 0.9);
    wave(
        BrandColors.lime, h - 32, 5 * swell, math.pi * 0.6 - t * math.pi * 1.2);
  }

  @override
  bool shouldRepaint(_WavesPainter old) => old.t != t;
}

/// Bypass AnimatedSize entirely when motion is disabled. A zero-duration
/// controller can trigger another layout while processing field errors.
Widget authResize(BuildContext context,
    {required Alignment alignment, required Widget child}) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  return AnimatedSize(
      duration: AuthHeader.duration,
      curve: AuthHeader.curve,
      alignment: alignment,
      child: child);
}
