import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/utils/suitcase_progress.dart';
import '../../../common/widgets/duck_3d.dart';
import '../../../common/widgets/suitcase_view.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../logic/passport_controller.dart';
import '../../../common/widgets/app_icon.dart';

String suitcaseLevelName(AppLocalizations l10n, int level) => switch (level) {
      0 => l10n.suitcaseLevel0,
      1 => l10n.suitcaseLevel1,
      2 => l10n.suitcaseLevel2,
      3 => l10n.suitcaseLevel3,
      _ => l10n.suitcaseLevel4,
    };

String _extraName(AppLocalizations l10n, SuitcaseExtra e) => switch (e) {
      SuitcaseExtra.tag => l10n.suitcaseExtraTag,
      SuitcaseExtra.strap => l10n.suitcaseExtraStrap,
      SuitcaseExtra.goldWheels => l10n.suitcaseExtraGoldWheels,
      SuitcaseExtra.goldHandle => l10n.suitcaseExtraGoldHandle,
    };

String _goalCount(AppLocalizations l10n, SuitcaseGoal goal, int n) =>
    switch (goal) {
      SuitcaseGoal.trips => l10n.suitcaseTrips(n),
      SuitcaseGoal.cities => l10n.suitcaseCities(n),
      SuitcaseGoal.countries => l10n.suitcaseCountries(n),
    };

/// The duck stage in the profile: level, the 3D duck that grows with it
/// (city stickers on its backpack), the next extra still locked, miles to the next level
/// and how to earn more. Tap explains how it grows.
class SuitcaseCard extends ConsumerWidget {
  const SuitcaseCard({super.key, this.footer});

  /// Shown at the bottom of the card, under the miles (the profile's
  /// trips, cities and countries).
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(suitcaseProgressProvider);
    if (p == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final on = scheme.onPrimaryContainer;
    final next = p.nextExtra;
    final nextAt = p.nextLevelAt;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration:
          BoxDecoration(borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
      // In front, or the square Material would cover the rounded corners.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Material(
        color: scheme.surface,
        child: InkWell(
          onTap: () => _showHow(context, p),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.space12,
                          vertical: AppSizes.space4),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      child: Text(
                        l10n.suitcaseLevel(p.level + 1),
                        style: text.labelLarge
                            ?.copyWith(color: scheme.onPrimary, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: AppSizes.space8),
                    Expanded(
                      child: Text(suitcaseLevelName(l10n, p.level),
                          textAlign: TextAlign.end,
                          style: text.titleMedium?.copyWith(color: on)),
                    ),
                  ],
                ),
                SizedBox(
                  height: 156,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Duck3D(
                        size: 152,
                        level: p.level,
                        stickers: [
                          for (final s in p.stickers)
                            SuitcaseSticker.fromStamp(s)
                        ],
                        extras: p.extras,
                        semanticLabel: l10n.suitcaseTitle,
                      ),
                      if (next != null)
                        Positioned(
                          right: 0,
                          top: 16,
                          child: _LockedExtra(
                            name: _extraName(l10n, next.extra),
                            missing: l10n.suitcaseStillNeeded(
                                _goalCount(l10n, next.goal, next.missing)),
                          ),
                        ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: p.levelProgress,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: AppSizes.space8),
                // Wraps under large text instead of running off the card.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSizes.space8,
                  children: [
                    Text(l10n.suitcaseMilesTotal(p.miles),
                        style: text.labelLarge?.copyWith(color: on)),
                    Text(
                      nextAt == null
                          ? l10n.suitcaseAllExtras
                          : l10n.suitcaseNextLevelAt(p.level + 2, nextAt),
                      style: text.bodySmall
                          ?.copyWith(color: on.withValues(alpha: 0.75)),
                    ),
                  ],
                ),
                if (footer != null) ...[
                  const SizedBox(height: AppSizes.space12),
                  Divider(
                      height: 1, thickness: 1, color: scheme.outlineVariant),
                  const SizedBox(height: AppSizes.space8),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showHow(BuildContext context, SuitcaseProgress p) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget row(AppIconData icon, String label, String trailing,
            {bool muted = false}) =>
        ListTile(
          dense: true,
          leading: AppIcon(icon,
              color: muted ? scheme.outlineVariant : scheme.primary),
          title: Text(label, style: text.bodyLarge),
          trailing: Text(trailing,
              style: text.titleSmall?.copyWith(color: scheme.primary)),
        );
    Widget group(List<Widget> rows) => ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          child: Material(color: scheme.surface, child: Column(children: rows)),
        );

    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSizes.screenEdge,
              AppSizes.space8, AppSizes.screenEdge, AppSizes.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.suitcaseHowTitle, style: text.titleLarge),
              const SizedBox(height: AppSizes.space16),
              Text(l10n.suitcaseEarnHeader, style: text.titleSmall),
              const SizedBox(height: AppSizes.space8),
              group([
                for (final (icon, label, miles) in [
                  (AppIcons.trips, l10n.suitcaseEarnTrip, milesPerTrip),
                  (AppIcons.city, l10n.suitcaseEarnCity, milesPerCity),
                  (
                    AppIcons.placeChecked,
                    l10n.suitcaseEarnCheckIn,
                    milesPerCheckIn
                  ),
                  (AppIcons.world, l10n.suitcaseEarnCountry, milesPerCountry),
                  (
                    AppIcons.checklist,
                    l10n.suitcaseEarnPacked,
                    milesPerPackedTrip
                  ),
                ])
                  row(icon, label, '+$miles'),
              ]),
              const SizedBox(height: AppSizes.space16),
              Text(l10n.suitcaseExtrasHeader, style: text.titleSmall),
              const SizedBox(height: AppSizes.space8),
              group([
                for (final e in suitcaseExtraRules.entries)
                  row(
                    p.extras.contains(e.key) ? AppIcons.done : AppIcons.lock,
                    _extraName(l10n, e.key),
                    _goalCount(l10n, e.value.goal, e.value.need),
                    muted: !p.extras.contains(e.key),
                  ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The next extra, still locked, beside the duck.
class _LockedExtra extends StatelessWidget {
  const _LockedExtra({required this.name, required this.missing});

  final String name;
  final String missing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      width: 108,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.space8, vertical: AppSizes.space8),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          AppIcon(AppIcons.lock, size: 18, color: scheme.primary),
          const SizedBox(height: AppSizes.space2),
          // Long names („Sonnenbrille“) shrink instead of breaking mid-word.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(name,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: text.labelSmall?.copyWith(fontWeight: FontWeight.w600)),
          ),
          Text(missing,
              textAlign: TextAlign.center,
              style: text.labelSmall
                  ?.copyWith(fontSize: 11, color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
