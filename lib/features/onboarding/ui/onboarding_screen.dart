import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/locale_controller.dart';
import '../../../common/widgets/brand_mark.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';
import '../../../core/services/preferences_service.dart';
import '../../../l10n/l10n.dart';
import '../widgets/onboarding_scenes.dart';

/// Three pages, one per promise of Out We Go: plan together, get a day plan,
/// split costs. Each has an animated scene in the brand colours
/// (widgets/onboarding_scenes.dart) that drifts with the page swipe.
const _pageCount = 3;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.preview = false});

  /// Opened from the dev page: finishing goes back and changes nothing.
  final bool preview;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLast => _currentPage == _pageCount - 1;

  Future<void> _next() async {
    if (!_isLast) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      await _finish();
    }
  }

  Future<void> _finish() async {
    if (widget.preview) {
      context.pop();
      return;
    }
    await PreferencesService.setOnboardingShown();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = [
      (l10n.onboarding1Lead, l10n.onboarding1Accent, l10n.onboarding1Body),
      (l10n.onboarding2Lead, l10n.onboarding2Accent, l10n.onboarding2Body),
      (l10n.onboarding3Lead, l10n.onboarding3Accent, l10n.onboarding3Body),
    ];

    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _pageCount,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (context, i) => _OnboardingPage(
                index: i,
                controller: _pageController,
                active: i == _currentPage,
                lead: pages[i].$1,
                accent: pages[i].$2,
                body: pages[i].$3,
              ),
            ),
            // Logo top left, language top right, on every page.
            const Positioned(
              top: 0,
              left: AppSizes.space24,
              right: AppSizes.screenEdge,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(top: AppSizes.space8),
                  child: Row(
                    children: [
                      BrandMark(size: 40),
                      Spacer(),
                      _LanguageChip(),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: AppSizes.space24,
              right: AppSizes.space24,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.space16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Dots(count: _pageCount, active: _currentPage),
                      const SizedBox(height: AppSizes.space24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _next,
                          child: Text(
                            _isLast
                                ? l10n.onboardingGetStarted
                                : l10n.onboardingNext,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.space4),
                      Center(
                        child: TextButton(
                          onPressed: _finish,
                          child: Text(l10n.onboardingGuest),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.index,
    required this.controller,
    required this.active,
    required this.lead,
    required this.accent,
    required this.body,
  });

  final int index;
  final PageController controller;
  final bool active;
  final String lead;
  final String accent;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(builder: (context, box) {
      final textHeight = box.maxHeight * 0.46;
      return Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: box.maxHeight * 0.11,
            height: box.maxHeight * 0.42,
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, scene) {
                // -1..1 while this page slides out or in: the scene drifts
                // a little slower than the page and fades at the edges.
                final page =
                    controller.hasClients && controller.position.haveDimensions
                        ? controller.page ?? index.toDouble()
                        : index.toDouble();
                final offset = (index - page).clamp(-1.0, 1.0);
                return Opacity(
                  opacity: 1 - offset.abs() * 0.6,
                  child: Transform.translate(
                    offset: Offset(offset * box.maxWidth * 0.35, 0),
                    child: scene,
                  ),
                );
              },
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: switch (index) {
                    0 => SwipeVoteScene(active: active),
                    1 => RouteScene(active: active),
                    _ => SplitScene(active: active),
                  },
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: textHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.space24,
                AppSizes.space24,
                AppSizes.space24,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$lead '),
                        // Coral underline: navy is kept for the button.
                        TextSpan(
                          text: accent,
                          style: const TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: BrandColors.coral,
                            decorationThickness: 3,
                          ),
                        ),
                      ],
                    ),
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: AppSizes.space12),
                  Text(
                    body,
                    style: text.bodyLarge
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(right: AppSizes.space4),
            width: i == active ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == active ? scheme.primary : scheme.outlineVariant,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// DE | EN pill; the current language is filled with the tint.
class _LanguageChip extends ConsumerWidget {
  const _LanguageChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                onTap: () => ref
                    .read(localeControllerProvider.notifier)
                    .setLanguage(code),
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
