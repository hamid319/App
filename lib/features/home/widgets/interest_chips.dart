import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/models/interest.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../../swipe/logic/discover_preferences_controller.dart';
import '../../swipe/widgets/discover_filters.dart';
import '../../../common/widgets/app_icon.dart';

/// One-tap categories under the Discover headline: they set the same
/// interests as the filter sheet, so the rows and the deck follow.
class InterestChips extends ConsumerWidget {
  const InterestChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prefs = ref.watch(discoverPreferencesProvider).value;
    if (prefs == null) return const SizedBox.shrink();
    final selected = prefs.interests;
    final ctrl = ref.read(discoverPreferencesProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    void set(Set<Interest> interests) =>
        ctrl.setFilters(interests: interests, radiusKm: prefs.radiusKm);

    Widget chip({
      required String label,
      AppIconData? icon,
      required bool on,
      required VoidCallback onTap,
    }) =>
        Padding(
          padding: const EdgeInsets.only(right: AppSizes.space8),
          child: FilterChip(
            avatar: icon == null
                ? null
                : AppIcon(icon, size: 18, color: on ? scheme.primary : null),
            label: Text(label),
            labelStyle: on
                ? TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)
                : null,
            selected: on,
            showCheckmark: false,
            onSelected: (_) => onTap(),
          ),
        );

    return SizedBox(
      height: 28 + MediaQuery.textScalerOf(context).scale(16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.screenEdge),
        children: [
          chip(
            label: l10n.interestAll,
            on: selected.isEmpty,
            onTap: () => set(const {}),
          ),
          // Same choice as the filter sheet: the deck has no food places.
          for (final i in Interest.values.where((i) => i != Interest.food))
            chip(
              label: interestLabel(l10n, i),
              icon: interestIcon(i),
              on: selected.contains(i),
              // Tabs: one category at a time; tapping the only active one
              // clears it. Several at once stay in the filter sheet.
              onTap: () => set(setEquals(selected, {i}) ? const {} : {i}),
            ),
        ],
      ),
    );
  }
}
