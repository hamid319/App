import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/account_entry.dart';
import '../../../app/locale_controller.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/brand_mark.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/errors/user_message.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/onboarding_controller.dart';
import '../widgets/hold_to_commit_button.dart';
import '../widgets/onboarding_city_picker.dart';
import '../widgets/onboarding_invite_sheet.dart';
import '../widgets/onboarding_scenes.dart';
import '../widgets/onboarding_stamp_reveal.dart';

/// Welcome, pick a first city, see its stamp waiting, then hold to commit:
/// an orange fill grows over the screen and the app opens on Discover in
/// that city (or on the feed without one).
/// The draft and saving live in [OnboardingController].
///
/// Leaving after the hold passes [onboardingHandoffExtra] as the route's
/// extra, so the router opens the next page without a transition: the
/// orange screen cuts straight to the app.
const onboardingHandoffExtra = 'onboarding-handoff';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.preview = false});

  /// Opened from the dev page: finishing goes back and changes nothing.
  final bool preview;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  /// The language picked on the chip in preview: shown here only, never
  /// saved and gone when the preview closes.
  Locale? _previewLocale;

  /// An account entry (joining a trip by code) is running.
  bool _entering = false;

  OnboardingController get _controller =>
      ref.read(onboardingControllerProvider.notifier);

  void _setLanguage(String code) {
    if (widget.preview) {
      setState(() => _previewLocale = Locale(code));
    } else {
      ref.read(localeControllerProvider.notifier).setLanguage(code);
    }
  }

  Future<void> _finishCommitted() =>
      _finish(() => _controller.completeCommitted(preview: widget.preview));

  Future<void> _finishGuest() =>
      _finish(() => _controller.completeGuest(preview: widget.preview));

  /// "I have an invite code or account": a sheet asks for a code or sends
  /// the user to sign in / create an account. A guest keeps the code as
  /// [pendingInviteCodeProvider], which the login or register page uses
  /// after auth ([finishAccountEntry]); a real account joins right away.
  /// The preview only says that nothing happened.
  Future<void> _openHaveInvite() async {
    if (_entering) return;
    final previewLocale = _previewLocale;
    final choice =
        await showOnboardingInviteSheet(context, locale: previewLocale);
    if (choice == null || !mounted) return;
    if (widget.preview) {
      final l10n = previewLocale == null
          ? context.l10n
          : lookupAppLocalizations(previewLocale);
      context.toast(l10n.onb2InvitePreviewNote);
      return;
    }
    // No code clears a stale one from an earlier visit to the sheet.
    ref.read(pendingInviteCodeProvider.notifier).set(choice.code);
    final account = ref.read(currentAccountProvider).value;
    if (account != null && !account.isGuest) {
      setState(() => _entering = true);
      try {
        await finishAccountEntry(context);
      } finally {
        if (mounted) setState(() => _entering = false);
      }
      return;
    }
    unawaited(context.push(switch (choice.action) {
      OnboardingAccountAction.signIn => '/login',
      OnboardingAccountAction.register => '/register',
    }));
  }

  /// Runs a completion; if saving fails the controller has released its
  /// guard, so the user sees a message and can try again.
  Future<void> _finish(Future<String?> Function() complete) async {
    try {
      _leave(await complete());
    } catch (e) {
      if (!mounted) return;
      context.toast(
        userMessage(e, fallback: context.l10n.errorGeneric, l10n: context.l10n),
        tone: ToastTone.error,
      );
    }
  }

  void _leave(String? route) {
    if (route == null || !mounted) return;
    if (widget.preview) {
      context.pop();
    } else {
      context.go(route, extra: onboardingHandoffExtra);
    }
  }

  /// Steps fade over this time and ignore taps meanwhile, so a quick second
  /// tap never lands on the next step.
  static const _stepSwitch = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Widget step = switch (state.step) {
      0 => _WelcomeStep(
          onLanguage: _setLanguage,
          onLetsGo: _controller.start,
          onGuest: _finishGuest,
          onHaveInvite: _openHaveInvite,
          entering: _entering,
        ),
      1 => _CityStep(state: state, controller: _controller),
      2 => _StampStep(
          state: state,
          onBack: _controller.back,
          onNext: _controller.continueFromStamp,
        ),
      _ => _CommitStep(
          state: state,
          onBack: _controller.back,
          onCommitted: _controller.startCommit,
          onFinished: _finishCommitted,
        ),
    };
    final canSwipeBack = state.step > 0 && !state.committing;
    final screen = AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: PopScope(
        // System back walks the steps back instead of leaving onboarding.
        canPop: state.step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _controller.back();
        },
        child: Scaffold(
          body: SafeArea(
            child: _EdgeSwipeBack(
              enabled: canSwipeBack,
              onBack: _controller.back,
              child: AnimatedSwitcher(
                duration: _stepSwitch,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) => IgnorePointer(
                      ignoring: animation.status != AnimationStatus.completed,
                      child: child,
                    ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(state.step), child: step),
              ),
            ),
          ),
        ),
      ),
    );
    // Very large text breaks words mid-way and pushes the stamp off screen;
    // 1.5x still reads large and keeps every step on one screen.
    final scaled = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: screen,
    );
    final previewLocale = _previewLocale;
    return previewLocale == null
        ? scaled
        : Localizations.override(
            context: context,
            locale: previewLocale,
            child: scaled,
          );
  }
}

/// The iOS back swipe for the steps: onboarding is one route, so the
/// system gesture has nothing to pop. A drag from the left edge walks one
/// step back instead. Taps pass through to what lies below.
class _EdgeSwipeBack extends StatefulWidget {
  const _EdgeSwipeBack({
    required this.enabled,
    required this.onBack,
    required this.child,
  });

  final bool enabled;
  final VoidCallback onBack;
  final Widget child;

  @override
  State<_EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<_EdgeSwipeBack> {
  static const _edgeWidth = 20.0;
  static const _minDistance = 60.0;
  static const _minVelocity = 300.0;

  double _dragged = 0;

  @override
  Widget build(BuildContext context) {
    // Always the same tree, so the step switcher below keeps its state when
    // the gesture turns on or off.
    return Stack(
      children: [
        widget.child,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _edgeWidth,
          child: IgnorePointer(
            ignoring: !widget.enabled,
            child: GestureDetector(
              key: const Key('onboarding_edge_swipe'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (_) => _dragged = 0,
              onHorizontalDragUpdate: (details) => _dragged += details.delta.dx,
              onHorizontalDragEnd: (details) {
                final rtl = Directionality.of(context) == TextDirection.rtl;
                final distance = rtl ? -_dragged : _dragged;
                final velocity = details.primaryVelocity ?? 0;
                if (distance >= _minDistance ||
                    (rtl ? -velocity : velocity) >= _minVelocity) {
                  widget.onBack();
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    required this.onLanguage,
    required this.onLetsGo,
    required this.onGuest,
    required this.onHaveInvite,
    required this.entering,
  });

  final ValueChanged<String> onLanguage;
  final VoidCallback onLetsGo;
  final VoidCallback onGuest;
  final VoidCallback onHaveInvite;

  /// Joining a trip by code: the buttons wait.
  final bool entering;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.space24,
            AppSizes.space8,
            AppSizes.screenEdge,
            0,
          ),
          child: Row(
            children: [
              const BrandMark(size: 40),
              const Spacer(),
              _LanguageChip(onSelect: onLanguage),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.space24,
                AppSizes.space16,
                AppSizes.space24,
                AppSizes.space16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: box.maxHeight * 0.38,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SwipeVoteScene(
                        active: !isOnboardingReducedMotion(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.space24),
                  Text(l10n.onb2WelcomeTitle, style: text.headlineMedium),
                  const SizedBox(height: AppSizes.space12),
                  for (final line in [
                    l10n.onb2WelcomeLine1,
                    l10n.onb2WelcomeLine2,
                    l10n.onb2WelcomeLine3,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSizes.space4),
                      child: Text(
                        line,
                        style: text.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  const SizedBox(height: AppSizes.space24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: const Key('onboarding_lets_go'),
                      onPressed: entering ? null : onLetsGo,
                      child: Text(l10n.onb2LetsGo),
                    ),
                  ),
                  const SizedBox(height: AppSizes.space8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const Key('onboarding_guest'),
                      onPressed: entering ? null : onGuest,
                      child: Text(l10n.onboardingGuest),
                    ),
                  ),
                  const SizedBox(height: AppSizes.space4),
                  Center(
                    child: TextButton(
                      key: const Key('onboarding_have_invite'),
                      onPressed: entering ? null : onHaveInvite,
                      child: entering
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.onb2HaveInvite,
                              textAlign: TextAlign.center,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CityStep extends StatelessWidget {
  const _CityStep({required this.state, required this.controller});

  final OnboardingState state;
  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        _StepTopBar(
          step: 1,
          onBack: controller.back,
          trailing: TextButton(
            key: const Key('onboarding_skip_city'),
            onPressed: controller.skipCity,
            child: Text(l10n.onb2Skip),
          ),
        ),
        Expanded(
          child: OnboardingCityPicker(
            selectedCity: state.selectedCity,
            notSureSelected: state.notSureSelected,
            onSelectCity: controller.selectCity,
            onSelectNotSure: controller.selectNotSure,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.space24,
            AppSizes.space8,
            AppSizes.space24,
            AppSizes.space16,
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('onboarding_city_continue'),
              onPressed: state.canContinue ? controller.continueFromCity : null,
              child: Text(l10n.onboardingNext),
            ),
          ),
        ),
      ],
    );
  }
}

class _StampStep extends StatelessWidget {
  const _StampStep({
    required this.state,
    required this.onBack,
    required this.onNext,
  });

  final OnboardingState state;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StepTopBar(step: 2, onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.space24,
              AppSizes.space16,
              AppSizes.space24,
              AppSizes.space24,
            ),
            child: OnboardingStampReveal(city: state.selectedCity),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.space24,
            AppSizes.space8,
            AppSizes.space24,
            AppSizes.space16,
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: const Key('onboarding_stamp_next'),
              onPressed: onNext,
              child: Text(context.l10n.onboardingNext),
            ),
          ),
        ),
      ],
    );
  }
}

/// The last step: hold the button. While the finger holds, an orange
/// circle grows out of the button, slowly at first, and reaches the farthest
/// screen corner just as the ring completes; the button and its text turn
/// cream as it covers them. The tap fallback runs the same fill on its own.
/// Under reduced motion the orange fades in instead.
class _CommitStep extends StatefulWidget {
  const _CommitStep({
    required this.state,
    required this.onBack,
    required this.onCommitted,
    required this.onFinished,
  });

  final OnboardingState state;
  final VoidCallback onBack;
  final VoidCallback onCommitted;
  final VoidCallback onFinished;

  @override
  State<_CommitStep> createState() => _CommitStepState();
}

class _CommitStepState extends State<_CommitStep>
    with SingleTickerProviderStateMixin {
  /// From where the hold left the fill to a full screen (the tap fallback
  /// starts it from zero).
  static const _cover = Duration(milliseconds: 500);

  /// The full orange screen stays this long before the app opens.
  static const _pause = Duration(milliseconds: 150);

  final GlobalKey _ringKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();
  late final AnimationController _fill = AnimationController(
    vsync: this,
    duration: _cover,
  );
  bool _committed = false;

  @override
  void didUpdateWidget(_CommitStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The controller released the commit (saving failed): clear the fill
    // so the page can be used again; the button resets itself.
    if (oldWidget.state.committing && !widget.state.committing) {
      _committed = false;
      _fill.value = 0;
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  void _onProgress(double value) {
    // The hold's ring drives the fill one to one until it commits; then
    // the fill finishes on its own (only needed after the tap fallback).
    if (!_committed) _fill.value = value;
  }

  Future<void> _onCommitted() async {
    if (_committed) return;
    _committed = true;
    widget.onCommitted();
    if (isOnboardingReducedMotion(context)) {
      _fill.value = 1;
    } else {
      await _fill.animateTo(1);
    }
    await Future<void>.delayed(_pause);
    if (mounted) widget.onFinished();
  }

  /// The fill's geometry in this step's coordinates, or null before layout.
  _FillGeometry? _geometry(BuildContext context) {
    final me = context.findRenderObject() as RenderBox?;
    final ring = _ringKey.currentContext?.findRenderObject() as RenderBox?;
    final content =
        _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (me == null || ring == null || content == null) return null;
    if (!me.attached || !ring.attached || !content.attached) return null;
    Offset local(RenderBox box, Offset p) =>
        me.globalToLocal(box.localToGlobal(p));
    final center = local(ring, ring.size.center(Offset.zero));
    // The screen's top left is the global origin.
    final screen = me.globalToLocal(Offset.zero) & MediaQuery.sizeOf(context);
    final contentRect = Rect.fromPoints(
      local(content, Offset.zero),
      local(content, content.size.bottomRight(Offset.zero)),
    );
    return _FillGeometry(
      center: center,
      far: _farthestCorner(center, screen),
      reach: _farthestCorner(center, contentRect),
      screen: screen,
    );
  }

  static double _farthestCorner(Offset c, Rect r) => [
        r.topLeft,
        r.topRight,
        r.bottomLeft,
        r.bottomRight,
      ].map((p) => (p - c).distance).reduce(math.max);

  @override
  Widget build(BuildContext context) {
    final reduced = isOnboardingReducedMotion(context);
    return Column(
      children: [
        _StepTopBar(
          step: 3,
          onBack: widget.state.committing ? null : widget.onBack,
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _fill,
            builder: (context, _) {
              final geometry = _geometry(context);
              final radius = geometry == null
                  ? 0.0
                  : _FillPainter.radiusFor(_fill.value, geometry.far);
              // The content turns cream while the circle grows from the
              // button to the content's farthest corner; under reduced
              // motion it follows the fade.
              final double inverted = reduced
                  ? _fill.value
                  : geometry == null || _fill.value <= 0
                      ? 0
                      : ((radius - _FillPainter.startRadius) /
                              (geometry.reach - _FillPainter.startRadius))
                          .clamp(0.0, 1.0);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Painted behind the content but beyond this box, so it
                  // covers the top bar and the status bar too.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        key: const Key('onboarding_commit_fill'),
                        painter: _FillPainter(
                          progress: _fill.value,
                          geometry: geometry,
                          reduced: reduced,
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.space24,
                        AppSizes.space16,
                        AppSizes.space24,
                        AppSizes.space24,
                      ),
                      child: HoldToCommitButton(
                        key: _contentKey,
                        city: widget.state.selectedCity,
                        ringKey: _ringKey,
                        enabled: !widget.state.committing,
                        inverted: inverted,
                        onProgress: _onProgress,
                        onCommitted: _onCommitted,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Where the fill grows from and how far it must reach, in the commit
/// step's coordinates.
class _FillGeometry {
  const _FillGeometry({
    required this.center,
    required this.far,
    required this.reach,
    required this.screen,
  });

  /// The hold button's centre.
  final Offset center;

  /// Distance to the farthest screen corner: the circle's final radius.
  final double far;

  /// Distance to the content's farthest corner: by then all of it is cream.
  final double reach;

  /// The whole screen.
  final Rect screen;

  @override
  bool operator ==(Object other) =>
      other is _FillGeometry &&
      other.center == center &&
      other.far == far &&
      other.reach == reach &&
      other.screen == screen;

  @override
  int get hashCode => Object.hash(center, far, reach, screen);
}

/// The orange circle that grows out of the hold button until it covers the
/// whole screen; under reduced motion a full-screen fade instead.
class _FillPainter extends CustomPainter {
  const _FillPainter({
    required this.progress,
    required this.geometry,
    required this.reduced,
  });

  final double progress;
  final _FillGeometry? geometry;
  final bool reduced;

  /// The hold button's radius: the circle starts as the button.
  static const double startRadius = 44;

  /// Slow at first, so the growth stays visible for the whole hold, then
  /// fast to the farthest corner exactly at [progress] 1.
  static double radiusFor(double progress, double far) =>
      startRadius +
      (far - startRadius) * Curves.easeInQuad.transform(progress.clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = this.geometry;
    if (progress <= 0 || geometry == null) return;
    if (reduced) {
      canvas.drawRect(
        geometry.screen,
        Paint()
          ..color = BrandColors.orange.withValues(alpha: progress.clamp(0, 1)),
      );
      return;
    }
    canvas.drawCircle(
      geometry.center,
      radiusFor(progress, geometry.far),
      Paint()..color = BrandColors.orange,
    );
  }

  @override
  bool shouldRepaint(_FillPainter old) =>
      progress != old.progress ||
      geometry != old.geometry ||
      reduced != old.reduced;
}

/// Back (hidden when [onBack] is null), the step progress bar, and an
/// optional action on the right.
class _StepTopBar extends StatelessWidget {
  const _StepTopBar({required this.step, required this.onBack, this.trailing});

  final int step;
  final VoidCallback? onBack;
  final Widget? trailing;

  static const _total = 3;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.space4,
        AppSizes.space4,
        AppSizes.screenEdge,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Visibility(
                visible: onBack != null,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: IconButton(
                  onPressed: onBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing ?? const SizedBox.shrink(),
                ),
              ),
            ],
          ),
          // Its own row, so a long "Skip" at large text never squeezes it.
          Padding(
            padding: const EdgeInsets.only(
              left: AppSizes.space12,
              top: AppSizes.space4,
            ),
            child: Semantics(
              label: context.l10n.onb2StepProgress(step, _total),
              child: ExcludeSemantics(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: BrandColors.forest),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: step / _total,
                      child: Container(
                        decoration: BoxDecoration(
                          color: BrandColors.forest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// DE | EN pill; the current language is filled with the tint.
class _LanguageChip extends StatelessWidget {
  const _LanguageChip({required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSizes.space4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in supportedLanguageCodes)
            Semantics(
              button: true,
              selected: code == current,
              child: GestureDetector(
                onTap: () => onSelect(code),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.space12, vertical: AppSizes.space8),
                  decoration: BoxDecoration(
                    color:
                        code == current ? scheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    code.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color:
                          code == current ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
