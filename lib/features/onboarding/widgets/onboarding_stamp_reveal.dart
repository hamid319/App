import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/popular_cities.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import 'first_page_card.dart';
import 'hold_to_commit_button.dart';

/// Onboarding step "your stamp is waiting": the first page of the passport
/// for [city], where the stamp drops onto the card shortly after the page
/// opens (520 ms drop, squash and settle with a lime halo), and a line on
/// how to earn the real one: plan a trip there and check in. Under reduced
/// motion the stamp is simply there. No sound.
///
/// Sizes itself to its content; put it in a scrollable parent when the text
/// is large.
class OnboardingStampReveal extends StatefulWidget {
  const OnboardingStampReveal({super.key, required this.city});

  final PopularCity? city;

  @override
  State<OnboardingStampReveal> createState() => _OnboardingStampRevealState();
}

class _OnboardingStampRevealState extends State<OnboardingStampReveal>
    with SingleTickerProviderStateMixin {
  static const _delay = Duration(milliseconds: 450);
  static const _press = Duration(milliseconds: 520);

  /// Share of [_press] at which the stamp touches the page.
  static const _landing = 0.55;

  late final AnimationController _stamp = AnimationController(
    vsync: this,
    duration: _press,
  );

  Timer? _delayTimer;
  bool _started = false;
  bool _landed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (isOnboardingReducedMotion(context)) {
      _stamp.value = 1;
      return;
    }
    _stamp.addListener(_onTick);
    _delayTimer = Timer(_delay, _stamp.forward);
  }

  void _onTick() {
    if (_landed || _stamp.value < _landing) return;
    _landed = true;
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _stamp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    const palette = AppPalette.light;
    final lang = Localizations.localeOf(context).languageCode;
    final cityName = widget.city?.nameFor(lang);

    return Column(
      key: const Key('onboarding_stamp_reveal'),
      mainAxisSize: MainAxisSize.min,
      children: [
        // Until the stamp drops, the card shows the pale outline.
        AnimatedBuilder(
          animation: _stamp,
          builder: (context, _) => FirstPageStampMotion(
            animation: _stamp,
            child: FirstPageCard(
              city: widget.city,
              stamped: _stamp.value > 0,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.space24),
        Semantics(
          header: true,
          child: Text(
            cityName != null
                ? l10n.onb2StampPageTitleCity(cityName)
                : l10n.onb2StampPageTitleGeneric,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(color: palette.ink),
          ),
        ),
        const SizedBox(height: AppSizes.space8),
        Text(
          cityName != null
              ? l10n.onb2StampPageBodyCity(cityName)
              : l10n.onb2StampPageBodyGeneric,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: palette.ink2),
        ),
      ],
    );
  }
}
