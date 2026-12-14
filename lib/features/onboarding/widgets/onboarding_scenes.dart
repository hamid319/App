import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/colors.dart';
import '../../../common/widgets/app_icon.dart';

/// The three animated scenes of the onboarding, one per promise: swipe and
/// vote together, a day plan on the map, costs split by themselves. Drawn
/// with shapes and icons only (no people), in the brand colours.
///
/// Each scene loops while [active] (its page is on screen) and stands still
/// on a finished frame when the system asks to reduce motion.

/// Shared loop for a scene: a repeating controller that runs only while the
/// page is visible. [cycle] counts finished loops (the swipe deck uses it
/// to bring the next card to the top).
abstract class _LoopingScene extends StatefulWidget {
  const _LoopingScene({super.key, required this.active});

  final bool active;

  Duration get period;

  /// Frame shown when animations are off.
  double get stillFrame;

  Widget buildFrame(BuildContext context, double t, int cycle);

  @override
  State<_LoopingScene> createState() => _LoopingSceneState();
}

class _LoopingSceneState extends State<_LoopingScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)
        ..addListener(_countCycles);
  double _last = 0;
  int _cycle = 0;
  bool _still = false;

  void _countCycles() {
    if (_c.value < _last) _cycle++;
    _last = _c.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void didUpdateWidget(covariant _LoopingScene old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  void _sync() {
    if (_still) {
      _c.stop();
      _c.value = widget.stillFrame;
    } else if (widget.active) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
      _last = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => widget.buildFrame(context, _c.value, _cycle),
      );
}

/// 0 before [a], 1 after [b], eased in between.
double _span(double t, double a, double b, [Curve curve = Curves.easeInOut]) {
  if (t <= a) return 0;
  if (t >= b) return 1;
  return curve.transform((t - a) / (b - a));
}

/// Soft pastel disc behind a scene, breathing slowly.
class _Halo extends StatelessWidget {
  const _Halo({required this.color, required this.t, this.size = 250});

  final Color color;
  final double t;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = 1 + 0.04 * math.sin(t * 2 * math.pi);
    return Transform.scale(
      scale: s,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: 0.55),
            color.withValues(alpha: 0),
          ]),
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context, {double radius = 18}) =>
    BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
            color: Color(0x261F2A6B), blurRadius: 24, offset: Offset(0, 10)),
      ],
    );

/// A rounded bar standing in for a line of text.
class _Line extends StatelessWidget {
  const _Line({required this.width, this.color});

  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: 8,
        decoration: BoxDecoration(
          color: color ?? Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}

// ---------------------------------------------------------------------------
// Page 1: a deck of place cards. The top card swipes right with a heart,
// three hearts fill in (everyone liked it) and it becomes a match.

class SwipeVoteScene extends _LoopingScene {
  const SwipeVoteScene({super.key, required super.active});

  @override
  Duration get period => const Duration(milliseconds: 4200);

  @override
  double get stillFrame => 0.8;

  static const _places = [
    (AppIcons.museum, BrandColors.forest, BrandColors.forestLight),
    (AppIcons.noodles, BrandColors.coral, Color(0xFFFF8A4C)),
    (AppIcons.park, Color(0xFF0E9F7E), Color(0xFF3CC39C)),
  ];

  @override
  Widget buildFrame(BuildContext context, double t, int cycle) {
    final scheme = Theme.of(context).colorScheme;
    // Card under the swipe, then the next two.
    final top = cycle % 3;
    final swipe = _span(t, 0.62, 0.84, Curves.easeInCubic);
    final rise = _span(t, 0.74, 0.94, Curves.easeOutBack);
    final hearts = [
      _span(t, 0.16, 0.22, Curves.easeOutBack),
      _span(t, 0.24, 0.30, Curves.easeOutBack),
      _span(t, 0.32, 0.38, Curves.easeOutBack),
    ];
    final match = _span(t, 0.42, 0.52, Curves.easeOutBack);
    final burst = _span(t, 0.42, 0.66, Curves.easeOut);
    // Hearts, badge and burst belong to the top card: they leave with it.
    final fade = _span(t, 0, 0.06) * (1 - _span(t, 0.6, 0.68));

    Widget card(int i,
        {double dx = 0,
        double angle = 0,
        double scale = 1,
        double stamp = 0,
        double opacity = 1}) {
      final (icon, a, b) = _places[i % 3];
      return Opacity(
        opacity: opacity.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 176,
                height: 222,
                decoration: _cardDecoration(context, radius: 22),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [b, a],
                                ),
                              ),
                              child: AppIcon(icon,
                                  size: 64,
                                  color: Colors.white.withValues(alpha: 0.92)),
                            ),
                          ),
                          if (stamp > 0)
                            Positioned(
                              left: 10,
                              top: 10,
                              child: Transform.rotate(
                                angle: -0.25,
                                child: Opacity(
                                  opacity: stamp.clamp(0, 1),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      border: Border.all(
                                          color: BrandColors.heart, width: 3),
                                    ),
                                    child: const AppIcon(AppIcons.heartFilled,
                                        color: BrandColors.heart, size: 26),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _Line(width: 110),
                    const SizedBox(height: 6),
                    const _Line(width: 70),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 320,
      height: 280,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _Halo(color: scheme.primaryContainer, t: t, size: 280),
          // A new card slides in at the back while the deck moves up.
          Positioned(
            top: 22,
            child: card(top + 3, angle: 0.08, scale: 0.88, opacity: 0.6 * rise),
          ),
          Positioned(
            top: 22,
            child: card(top + 2,
                angle: 0.08 - 0.03 * rise,
                scale: 0.88 + 0.06 * rise,
                opacity: 0.6 + 0.4 * rise),
          ),
          Positioned(
            top: 22,
            child: card(top + 1,
                angle: 0.05 - 0.09 * rise, scale: 0.94 + 0.06 * rise),
          ),
          Positioned(
            top: 22,
            child: card(top,
                dx: swipe * 260,
                angle: -0.04 + swipe * 0.45,
                stamp: _span(t, 0.04, 0.14),
                opacity: 1 - _span(t, 0.78, 0.84)),
          ),
          // Three hearts fill in under the deck: everyone liked it.
          Positioned(
            bottom: 0,
            child: Opacity(
              opacity: fade,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: _cardDecoration(context, radius: 999),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final h in hearts)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AppIcon(AppIcons.heartFilled,
                                size: 22, color: scheme.surfaceContainerHigh),
                            Transform.scale(
                              scale: h,
                              child: const AppIcon(AppIcons.heartFilled,
                                  size: 22, color: BrandColors.heart),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Match: a ring bursts and a check badge lands on the card.
          if (burst > 0 && fade > 0)
            Positioned(
              top: 74,
              child: IgnorePointer(
                child: Opacity(
                  opacity: fade,
                  child: CustomPaint(
                    size: const Size(200, 200),
                    painter: _BurstPainter(progress: burst),
                  ),
                ),
              ),
            ),
          if (match > 0)
            Positioned(
              top: 140,
              child: Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: match,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: BrandColors.orange,
                      boxShadow: [
                        BoxShadow(
                            color: Color(0x40FF5A1F),
                            blurRadius: 16,
                            offset: Offset(0, 6)),
                      ],
                    ),
                    child: const AppIcon(AppIcons.check,
                        color: Colors.white, size: 34),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An expanding ring with confetti dots flying out.
class _BurstPainter extends CustomPainter {
  const _BurstPainter({required this.progress});

  final double progress;

  static const _colors = [
    BrandColors.coral,
    BrandColors.lime,
    BrandColors.heart,
    BrandColors.amber,
    BrandColors.forestLight,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final p = progress;
    final alpha = (1 - p).clamp(0.0, 1.0);
    canvas.drawCircle(
      c,
      20 + 70 * p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * (1 - p) + 0.5
        ..color = BrandColors.coral.withValues(alpha: alpha),
    );
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * 2 * math.pi + 0.3;
      final r = 30 + 75 * Curves.easeOut.transform(p);
      final dot = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawCircle(
        dot,
        i.isEven ? 4.5 : 3,
        Paint()..color = _colors[i % _colors.length].withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}

// ---------------------------------------------------------------------------
// Page 2: a small map. Stops drop in one after the other while the walking
// route draws itself between them, then a marker walks it.

class RouteScene extends _LoopingScene {
  const RouteScene({super.key, required super.active});

  @override
  Duration get period => const Duration(milliseconds: 4800);

  @override
  double get stillFrame => 0.8;

  static const _stops = [Offset(46, 150), Offset(140, 86), Offset(236, 52)];

  /// Route progress (0..1) at which each stop is reached.
  static const _stopAt = [0.0, 0.5, 1.0];

  static Path routePath() => Path()
    ..moveTo(_stops[0].dx, _stops[0].dy)
    ..cubicTo(70, 118, 104, 100, _stops[1].dx, _stops[1].dy)
    ..cubicTo(176, 72, 204, 50, _stops[2].dx, _stops[2].dy);

  @override
  Widget buildFrame(BuildContext context, double t, int cycle) {
    final scheme = Theme.of(context).colorScheme;
    final draw = _span(t, 0.12, 0.6);
    final walk = _span(t, 0.62, 0.88);
    final fade = 1 - _span(t, 0.9, 1.0);
    final day = t < 0.5 ? 0 : 1;

    return SizedBox(
      width: 320,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _Halo(color: BrandColors.lime, t: t, size: 280),
          Container(
            width: 290,
            padding: const EdgeInsets.all(10),
            decoration: _cardDecoration(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Day tabs: the plan fills day after day.
                Row(
                  children: [
                    for (var d = 0; d < 3; d++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
                        width: d == day ? 46 : 30,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: d == day
                              ? scheme.primary
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${d + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: d == day
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 270,
                    height: 190,
                    child: CustomPaint(
                      painter: _MapPainter(
                        land: scheme.surfaceContainerHigh,
                        street: scheme.surface,
                        draw: draw,
                        fade: fade,
                      ),
                      child: Stack(
                        children: [
                          for (var i = 0; i < _stops.length; i++)
                            _drop(i, t, fade),
                          if (walk > 0 && fade > 0) _walker(walk, fade),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drop(int i, double t, double fade) {
    // Each pin falls in just as the route reaches it.
    final at = 0.12 + 0.48 * _stopAt[i];
    final p = _span(t, at - 0.06, at + 0.1, Curves.elasticOut);
    final s = _stops[i];
    return Positioned(
      left: s.dx - 15,
      top: s.dy - 36,
      child: Opacity(
        opacity: (_span(t, at - 0.06, at) * fade).clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, -24 * (1 - p)),
          child: _Pin(number: i + 1),
        ),
      ),
    );
  }

  Widget _walker(double walk, double fade) {
    final metric = routePath().computeMetrics().first;
    final tangent = metric.getTangentForOffset(metric.length * walk);
    final pos = tangent?.position ?? _stops.last;
    return Positioned(
      left: pos.dx - 9,
      top: pos.dy - 9,
      child: Opacity(
        opacity: fade,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: BrandColors.coral,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x55FF5A1F), blurRadius: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 38,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 26,
            child: Transform.rotate(
              angle: math.pi / 4,
              child:
                  Container(width: 10, height: 10, color: BrandColors.forest),
            ),
          ),
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: BrandColors.forest,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.land,
    required this.street,
    required this.draw,
    required this.fade,
  });

  final Color land;
  final Color street;
  final double draw;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = land);
    // A few streets, a river and two parks, so it reads as a city map.
    final streets = Paint()
      ..color = street
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        const Offset(-10, 60), Offset(size.width + 10, 30), streets);
    canvas.drawLine(const Offset(90, -10), const Offset(70, 200), streets);
    canvas.drawLine(const Offset(190, -10), const Offset(210, 200), streets);
    canvas.drawLine(
        Offset(-10, size.height * 0.62), Offset(size.width + 10, 120), streets);
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.86)
        ..quadraticBezierTo(
            size.width * 0.5, size.height * 0.7, size.width, size.height * 0.9)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = const Color(0xFFAED8F2),
    );
    final park = Paint()..color = const Color(0xFFCFE8C9);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(200, 92, 58, 40), const Radius.circular(10)),
        park);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 16, 50, 30), const Radius.circular(10)),
        park);

    if (draw <= 0 || fade <= 0) return;
    final metric = RouteScene.routePath().computeMetrics().first;
    final part = metric.extractPath(0, metric.length * draw);
    final dash = Paint()
      ..color = BrandColors.coral.withValues(alpha: fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    // Dotted walking line.
    for (final m in part.computeMetrics()) {
      for (double d = 0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.draw != draw ||
      old.fade != fade ||
      old.land != land ||
      old.street != street;
}

// ---------------------------------------------------------------------------
// Page 3: a receipt slides in, its total counts up, and it splits into
// three equal shares that settle on three balances with a check.

class SplitScene extends _LoopingScene {
  const SplitScene({super.key, required super.active});

  @override
  Duration get period => const Duration(milliseconds: 4600);

  @override
  double get stillFrame => 0.88;

  static const _totalCents = 8460;
  static const _shareColors = [
    BrandColors.coral,
    Color(0xFF0E9F7E),
    BrandColors.amber,
  ];

  @override
  Widget buildFrame(BuildContext context, double t, int cycle) {
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final money = NumberFormat.currency(locale: locale, symbol: '€');
    final slide = _span(t, 0.0, 0.18, Curves.easeOutCubic);
    final lines = [
      for (var i = 0; i < 3; i++) _span(t, 0.14 + i * 0.06, 0.24 + i * 0.06),
    ];
    final count = _span(t, 0.3, 0.5, Curves.easeOutCubic);
    final split = _span(t, 0.52, 0.74, Curves.easeInOutCubic);
    final done = _span(t, 0.76, 0.86, Curves.easeOutBack);
    final fade = 1 - _span(t, 0.92, 1.0);
    final total = (_totalCents * count).round() / 100;
    final share = _totalCents / 3 / 100;

    return SizedBox(
      width: 320,
      height: 280,
      child: Opacity(
        opacity: fade,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _Halo(color: const Color(0xFFBFEBDD), t: t, size: 280),
            // The receipt, with a zigzag bottom edge.
            Positioned(
              top: 10 + 40 * (1 - slide),
              child: Opacity(
                opacity: slide,
                child: ClipPath(
                  clipper: const _ZigzagClipper(),
                  child: Container(
                    width: 190,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    color: scheme.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: BrandColors.lime,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const AppIcon(AppIcons.food,
                                  size: 18, color: BrandColors.forest),
                            ),
                            const SizedBox(width: 10),
                            const _Line(width: 90),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Opacity(
                              opacity: lines[i],
                              child: Row(
                                children: [
                                  _Line(width: [80.0, 60.0, 72.0][i]),
                                  const Spacer(),
                                  _Line(
                                      width: 30, color: scheme.outlineVariant),
                                ],
                              ),
                            ),
                          ),
                        Divider(height: 14, color: scheme.outlineVariant),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            money.format(total),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                              fontFeatures: const [
                                ui.FontFeature.tabularFigures()
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Three shares fly from the total to three balance chips.
            for (var i = 0; i < 3; i++)
              _shareChip(context, i, split, done, money.format(share)),
          ],
        ),
      ),
    );
  }

  Widget _shareChip(
      BuildContext context, int i, double split, double done, String label) {
    final scheme = Theme.of(context).colorScheme;
    // From the receipt total (centre) out to the row at the bottom.
    final from = const Offset(0, 40);
    final to = Offset((i - 1) * 100.0, 112);
    final pos = Offset.lerp(from, to, split)!;
    final arc = -40 * math.sin(split * math.pi);
    final visible = split > 0;
    return Positioned(
      left: 160 + pos.dx - 46,
      top: 140 + pos.dy + arc - 18,
      child: Opacity(
        opacity: visible ? _span(split, 0, 0.2) : 0,
        child: Container(
          width: 92,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: _cardDecoration(context, radius: 999),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _shareColors[i],
                ),
                child: done > 0
                    ? Transform.scale(
                        scale: done,
                        child: const AppIcon(AppIcons.check,
                            size: 16, color: Colors.white),
                      )
                    : null,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Receipt paper: straight top, zigzag torn bottom.
class _ZigzagClipper extends CustomClipper<Path> {
  const _ZigzagClipper();

  @override
  Path getClip(Size size) {
    const tooth = 10.0;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - tooth);
    var x = size.width;
    var down = true;
    while (x > 0) {
      x = math.max(0, x - tooth);
      path.lineTo(x, down ? size.height : size.height - tooth);
      down = !down;
    }
    return path
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(_ZigzagClipper old) => false;
}
