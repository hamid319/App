import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// The "first page" of the onboarding: the chosen city as a passport page,
/// with its real coordinates and a stamp in the corner. Pale outline until
/// [stamped]; the real passport stamp still comes from a check-in, this card
/// writes nothing.
///
/// Sizes itself to its content (no scrolling), so put it in a scrollable
/// parent when the text is large.
class FirstPageCard extends StatelessWidget {
  const FirstPageCard({
    super.key,
    required this.city,
    this.stamped = false,
  });

  final PopularCity? city;
  final bool stamped;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    const palette = AppPalette.light;
    final lang = Localizations.localeOf(context).languageCode;
    final city = this.city;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.space24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.onb2CardHeader,
                  style: text.labelSmall?.copyWith(
                    color: palette.ink2,
                    letterSpacing: 1.6,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (city != null)
                ExcludeSemantics(
                  child: Text(
                    _flagEmoji(city.countryCode),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.space24),
          Text(
            city?.nameFor(lang) ?? l10n.onb2CardFallbackCity,
            style: text.headlineLarge?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (city != null) ...[
            const SizedBox(height: AppSizes.space4),
            ExcludeSemantics(
              child: Text(
                formatCoordinates(city.lat, city.lng, lang),
                style: text.bodyMedium?.copyWith(
                  color: palette.ink2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSizes.space24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n.onb2CardStampCaption,
                  style: text.bodySmall?.copyWith(color: palette.ink2),
                ),
              ),
              const SizedBox(width: AppSizes.space12),
              ExcludeSemantics(
                child: Transform.rotate(
                  angle: -8 * math.pi / 180,
                  child: _Stamp(
                    label: (city?.nameFor(lang) ?? l10n.onb2StampLabelFallback)
                        .toUpperCase(),
                    stamped: stamped,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Drives the stamp of the [FirstPageCard]s below it: 0 to 1 over the
/// stamp's press (drop, squash, settle, plus a lime halo after the landing).
/// Without it a stamped card shows the stamp at rest.
class FirstPageStampMotion extends InheritedWidget {
  const FirstPageStampMotion({
    super.key,
    required this.animation,
    required super.child,
  });

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<FirstPageStampMotion>()
      ?.animation;

  @override
  bool updateShouldNotify(FirstPageStampMotion oldWidget) =>
      animation != oldWidget.animation;
}

/// `38.7223° N · 9.1393° W`; German uses a decimal comma and O for east.
String formatCoordinates(double lat, double lng, String languageCode) {
  final de = languageCode == 'de';
  String part(double value, String pos, String neg) {
    final number = value.abs().toStringAsFixed(4);
    return '${de ? number.replaceAll('.', ',') : number}° '
        '${value >= 0 ? pos : neg}';
  }

  return '${part(lat, 'N', 'S')} · ${part(lng, de ? 'O' : 'E', 'W')}';
}

/// Regional-indicator flag for a two-letter country code ("DE" -> 🇩🇪).
String _flagEmoji(String countryCode) {
  if (countryCode.length != 2) return '';
  final upper = countryCode.toUpperCase();
  return String.fromCharCodes([
    0x1F1E6 + upper.codeUnitAt(0) - 0x41,
    0x1F1E6 + upper.codeUnitAt(1) - 0x41,
  ]);
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.label, required this.stamped});

  static const double size = 76;

  final String label;
  final bool stamped;

  // Drop from large, squash under, settle (the passport's StampPress curve).
  static final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 1.6, end: 0.94)
          .chain(CurveTween(curve: Curves.easeInQuad)),
      weight: 55,
    ),
    TweenSequenceItem(tween: Tween(begin: 0.94, end: 1.04), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 1.04, end: 1.0), weight: 25),
  ]);

  @override
  Widget build(BuildContext context) {
    final face = SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StampPainter(stamped: stamped),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: stamped
                      ? AppPalette.light.surface
                      : AppPalette.light.ink3,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final motion = stamped ? FirstPageStampMotion.maybeOf(context) : null;
    if (motion == null) return face;

    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        final t = motion.value;
        return CustomPaint(
          foregroundPainter: _HaloPainter(
            // The halo starts when the stamp lands (55 %).
            progress: ((t - 0.55) / 0.45).clamp(0.0, 1.0),
          ),
          child: Opacity(
            opacity: (t / 0.4).clamp(0.0, 1.0),
            child: Transform.scale(scale: _scale.transform(t), child: child),
          ),
        );
      },
      child: face,
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.stamped});

  final bool stamped;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    if (stamped) {
      canvas.drawCircle(center, radius, Paint()..color = BrandColors.forest);
      canvas.drawCircle(
        center,
        radius - 5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppPalette.light.surface.withValues(alpha: 0.7),
      );
      return;
    }
    final pale = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppPalette.light.ink3.withValues(alpha: 0.7);
    canvas.drawCircle(center, radius - 1, pale..strokeWidth = 2);
    canvas.drawCircle(center, radius - 6, pale..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) =>
      stamped != oldDelegate.stamped;
}

/// Lime ring that grows out of the stamp and fades (0 = none, 1 = gone).
class _HaloPainter extends CustomPainter {
  const _HaloPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final eased = Curves.easeOutCubic.transform(progress);
    final radius = size.shortestSide / 2 * (1 + 0.8 * eased);
    canvas.drawCircle(
      size.center(Offset.zero),
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - progress) + 1
        ..color = BrandColors.lime.withValues(alpha: 0.8 * (1 - progress)),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
