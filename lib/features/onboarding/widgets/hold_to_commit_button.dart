import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../common/widgets/brand_mark.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// Reduced motion from Flutter's flag or the platform setting (iOS "Reduce
/// Motion" only reaches Flutter through the accessibility features).
bool isOnboardingReducedMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ||
    View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

/// The onboarding's last action: press and hold the round button for
/// 900 ms (or tap the text button under it) to start exploring [city].
///
/// Completion runs on a timer, not on the animation, so reduced motion
/// neither finishes nor blocks it. [onCommitted] fires at most once.
/// With assistive navigation on, a plain button replaces the hold.
///
/// [onProgress] reports the hold's fill (0 to 1) as it runs and retracts,
/// and [ringKey] marks the round button, so the page can grow a fill out of
/// it. [inverted] (0 to 1) turns the button and the text cream as that
/// orange fill covers them.
class HoldToCommitButton extends StatefulWidget {
  const HoldToCommitButton({
    super.key,
    required this.city,
    required this.onCommitted,
    this.enabled = true,
    this.onProgress,
    this.ringKey,
    this.inverted = 0,
  });

  final PopularCity? city;
  final VoidCallback onCommitted;
  final bool enabled;
  final ValueChanged<double>? onProgress;
  final GlobalKey? ringKey;
  final double inverted;

  @override
  State<HoldToCommitButton> createState() => _HoldToCommitButtonState();
}

enum _Hint { idle, active, retry }

class _HoldToCommitButtonState extends State<HoldToCommitButton>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _threshold = Duration(milliseconds: 100);
  static const _fill = Duration(milliseconds: 800);
  static const _midpoint = Duration(milliseconds: 450);
  static const _total = Duration(milliseconds: 900);
  static const _retract = Duration(milliseconds: 220);
  static const _retryShown = Duration(milliseconds: 1800);

  static const double _buttonSize = 88;
  static const double _ringWidth = 4;
  static const double _ringGap = 4;
  static const double _ringBox = _buttonSize + 2 * (_ringGap + _ringWidth);

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: _fill,
  );

  final List<Timer> _pressTimers = [];
  Timer? _retryTimer;
  int? _pointer;
  Offset? _downPosition;
  ScrollPosition? _scroll;
  bool _committed = false;
  _Hint _hint = _Hint.idle;

  bool get _canPress => widget.enabled && !_committed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _progress.addListener(() => widget.onProgress?.call(_progress.value));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _cancel(showRetry: false);
    }
  }

  @override
  void didUpdateWidget(HoldToCommitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _cancel(showRetry: false);
    // Enabled again after a commit: the page could not finish (e.g. saving
    // failed), so the button starts over and can be held or tapped again.
    if (!oldWidget.enabled && widget.enabled && _committed) {
      _committed = false;
      _hint = _Hint.idle;
      // After this frame: the change notifies the page, which is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_committed) _progress.value = 0;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clearPressTimers();
    _detachScroll();
    _retryTimer?.cancel();
    _progress.dispose();
    super.dispose();
  }

  void _commit() {
    if (_committed || !widget.enabled) return;
    _committed = true;
    widget.onCommitted();
  }

  void _clearPressTimers() {
    for (final t in _pressTimers) {
      t.cancel();
    }
    _pressTimers.clear();
  }

  /// A scroll of the page around the button ends the hold: the finger is
  /// moving the page, not holding the button.
  void _onScroll() => _cancel(showRetry: true);

  void _detachScroll() {
    _scroll?.removeListener(_onScroll);
    _scroll = null;
  }

  void _onDown(PointerDownEvent event) {
    if (!_canPress || _pointer != null) return;
    _pointer = event.pointer;
    _downPosition = event.position;
    _scroll = context.findAncestorStateOfType<ScrollableState>()?.position
      ?..addListener(_onScroll);
    _retryTimer?.cancel();
    setState(() => _hint = _Hint.active);
    _pressTimers.addAll([
      Timer(_threshold, () {
        HapticFeedback.selectionClick();
        _progress.forward(from: 0);
      }),
      Timer(_midpoint, HapticFeedback.lightImpact),
      Timer(_total, () {
        _pointer = null;
        _clearPressTimers();
        _detachScroll();
        HapticFeedback.mediumImpact();
        _progress.value = 1;
        _commit();
      }),
    ]);
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer != _pointer) return;
    final p = event.localPosition;
    final inside =
        p.dx >= 0 && p.dy >= 0 && p.dx <= _ringBox && p.dy <= _ringBox;
    // Beyond touch slop a drag (e.g. the page's scroll) has started, even
    // when the finger is still over the button.
    final slop = MediaQuery.gestureSettingsOf(context).touchSlop ?? kTouchSlop;
    final dragged = (event.position - _downPosition!).distance > slop;
    if (!inside || dragged) _cancel(showRetry: true);
  }

  void _onEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _cancel(showRetry: true);
  }

  /// Stops a running hold before it completed and retracts the ring.
  void _cancel({required bool showRetry}) {
    if (_pointer == null || _committed) return;
    _pointer = null;
    _clearPressTimers();
    _detachScroll();
    if (!mounted) return;
    if (isOnboardingReducedMotion(context)) {
      _progress.value = 0;
    } else {
      _progress.animateBack(0, duration: _retract, curve: Curves.easeOutCubic);
    }
    setState(() => _hint = showRetry ? _Hint.retry : _Hint.idle);
    if (showRetry) {
      _retryTimer?.cancel();
      _retryTimer = Timer(_retryShown, () {
        if (mounted) setState(() => _hint = _Hint.idle);
      });
    }
  }

  void _onTapFallback() {
    if (!_canPress) return;
    _cancel(showRetry: false);
    HapticFeedback.lightImpact();
    _commit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    const palette = AppPalette.light;
    final cream = palette.surface;
    Color onFill(Color c) => Color.lerp(c, cream, widget.inverted)!;
    final lang = Localizations.localeOf(context).languageCode;
    final cityName = widget.city?.nameFor(lang);

    final title = Semantics(
      header: true,
      child: Text(
        cityName != null
            ? l10n.onb2CommitTitleCity(cityName)
            : l10n.onb2CommitTitleGeneric,
        textAlign: TextAlign.center,
        style: text.headlineSmall?.copyWith(color: onFill(palette.ink)),
      ),
    );
    final actionLabel = cityName != null
        ? l10n.onb2HoldSemanticsCity(cityName)
        : l10n.onb2HoldSemanticsGeneric;

    if (MediaQuery.accessibleNavigationOf(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          title,
          const SizedBox(height: AppSizes.space24),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: ElevatedButton(
              onPressed: _canPress ? _commit : null,
              child: Text(actionLabel, textAlign: TextAlign.center),
            ),
          ),
        ],
      );
    }

    final reduced = isOnboardingReducedMotion(context);
    final hint = switch (_hint) {
      _Hint.idle => l10n.onb2HoldHintIdle,
      _Hint.active => l10n.onb2HoldHintActive,
      _Hint.retry => l10n.onb2HoldHintRetry,
    };

    final button = Container(
      width: _buttonSize,
      height: _buttonSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onFill(BrandColors.orange),
        border: Border.all(color: palette.ink),
      ),
      alignment: Alignment.center,
      child: const SizedBox.square(
        dimension: 40,
        child: CustomPaint(painter: BrandMarkPainter()),
      ),
    );

    final holdArea = Semantics(
      button: true,
      enabled: _canPress,
      label: actionLabel,
      onTap: _canPress ? _commit : null,
      child: ExcludeSemantics(
        child: Listener(
          key: const Key('onboarding_hold_button'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onDown,
          onPointerMove: _onMove,
          onPointerUp: _onEnd,
          onPointerCancel: _onEnd,
          child: SizedBox.square(
            key: widget.ringKey,
            dimension: _ringBox,
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, child) => CustomPaint(
                painter: reduced
                    ? null
                    : _RingPainter(
                        progress: _progress.value,
                        width: _ringWidth,
                        track: Color.lerp(
                          palette.ink.withValues(alpha: 0.08),
                          cream.withValues(alpha: 0.35),
                          widget.inverted,
                        )!,
                        color: onFill(BrandColors.forest),
                      ),
                child: Center(child: child),
              ),
              child: button,
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        const SizedBox(height: AppSizes.space24),
        holdArea,
        if (reduced) ...[
          const SizedBox(height: AppSizes.space12),
          ExcludeSemantics(
            child: SizedBox(
              width: _ringBox,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) => Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: palette.ink),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: _progress.value,
                      minHeight: 4,
                      color: BrandColors.forest,
                      backgroundColor: palette.surface2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSizes.space12),
        ExcludeSemantics(
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: onFill(palette.ink2),
              fontWeight: widget.inverted > 0.5 ? FontWeight.w600 : null,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.space4),
        TextButton(
          key: const Key('onboarding_tap_fallback'),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: onFill(palette.ink),
            // Disabled once committed, while the fill still covers it.
            disabledForegroundColor:
                widget.inverted > 0 ? onFill(palette.ink) : null,
          ),
          onPressed: _canPress ? _onTapFallback : null,
          child: Text(
            cityName != null
                ? l10n.onb2TapFallbackCity(cityName)
                : l10n.onb2TapFallbackGeneric,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// The progress ring around the hold button (forest, cream under the
/// fill), drawn clockwise from
/// the top over a faint track.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.width,
    required this.track,
    required this.color,
  });

  final double progress;
  final double width;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      track != oldDelegate.track ||
      color != oldDelegate.color;
}
