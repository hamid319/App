import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/models/interest.dart';
import '../../../common/widgets/city_picker.dart';
import '../../../common/widgets/ticket.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../logic/discover_preferences_controller.dart';
import '../../../common/widgets/app_icon.dart';

String interestLabel(AppLocalizations l10n, Interest interest) =>
    switch (interest) {
      Interest.culture => l10n.interestCulture,
      Interest.nature => l10n.interestNature,
      Interest.history => l10n.interestHistory,
      Interest.beach => l10n.interestBeach,
      Interest.views => l10n.interestViews,
      Interest.family => l10n.interestFamily,
      Interest.nightlife => l10n.interestNightlife,
      Interest.food => l10n.interestFood,
      Interest.shopping => l10n.interestShopping,
    };

AppIconData interestIcon(Interest interest) => switch (interest) {
      Interest.culture => AppIcons.museum,
      Interest.nature => AppIcons.park,
      Interest.history => AppIcons.bank,
      Interest.beach => AppIcons.beach,
      Interest.views => AppIcons.nature,
      Interest.family => AppIcons.family,
      Interest.nightlife => AppIcons.nightlife,
      Interest.food => AppIcons.food,
      Interest.shopping => AppIcons.shopping,
    };

/// "Nearby" or the chosen city's name in the current language.
String placeLabel(BuildContext context, DiscoverPreferences prefs) {
  final city = prefs.city;
  if (city == null) return context.l10n.nearby;
  return city.nameFor(Localizations.localeOf(context).languageCode);
}

/// "📍 Lisbon ▾" chip in the Discover app bar.
class DiscoverLocationChip extends ConsumerWidget {
  const DiscoverLocationChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(discoverPreferencesProvider).value ??
        const DiscoverPreferences();
    final scheme = Theme.of(context).colorScheme;
    final label = '${context.l10n.locationTitle} ${placeLabel(context, prefs)}';
    final icon = prefs.city == null ? AppIcons.nearMe : AppIcons.place;
    // Keep the full location available to screen readers and on long press
    // when the app bar can no longer fit a legible label.
    if (MediaQuery.textScalerOf(context).scale(15) > 22) {
      return IconButton(
        tooltip: label,
        icon: AppIcon(icon, color: scheme.primary),
        onPressed: () => showLocationPicker(context, ref),
      );
    }
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: scheme.surface,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => showLocationPicker(context, ref),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSizes.space12,
                AppSizes.space8, AppSizes.space8, AppSizes.space8),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(
                    icon,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: AppSizes.space4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Text(
                      placeLabel(context, prefs),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  AppIcon(AppIcons.expand,
                      size: 18, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round filter button with a count badge while filters are active.
class DiscoverFilterButton extends ConsumerWidget {
  const DiscoverFilterButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(discoverPreferencesProvider).value ??
        const DiscoverPreferences();
    final active = prefs.activeFilterCount;
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: context.l10n.filtersTitle,
      style: IconButton.styleFrom(
        backgroundColor: active > 0 ? scheme.primary : scheme.surface,
        side: BorderSide.none,
      ),
      onPressed: () => showFilterSheet(context, ref),
      icon: Badge(
        isLabelVisible: active > 0,
        label: Text('$active'),
        child: AppIcon(
          AppIcons.filters,
          size: 20,
          color: active > 0 ? scheme.onPrimary : scheme.primary,
        ),
      ),
    );
  }
}

/// Where the solo deck looks for places.
Future<void> showLocationPicker(BuildContext context, WidgetRef ref) =>
    showCityPicker(
      context,
      selectedId: ref.read(discoverPreferencesProvider).value?.city?.id,
      onSelected: (city) =>
          ref.read(discoverPreferencesProvider.notifier).setCity(city),
    );

/// Interests (multi-select) and distance; applied together.
Future<void> showFilterSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late Set<Interest> _interests;
  late int _radius;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(discoverPreferencesProvider).value ??
        const DiscoverPreferences();
    _interests = {...prefs.interests};
    _radius = prefs.radiusKm;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenEdge,
          0,
          AppSizes.screenEdge,
          AppSizes.space16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.filtersTitle, style: text.headlineSmall),
            const SizedBox(height: AppSizes.space24),
            SectionLabel(l10n.interestsTitle),
            Text(
              l10n.interestsHint,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.space12),
            Wrap(
              spacing: AppSizes.space8,
              runSpacing: AppSizes.space8,
              children: [
                // The deck shows sights only, so a food filter could never
                // match there.
                for (final i
                    in Interest.values.where((i) => i != Interest.food))
                  Builder(builder: (context) {
                    final on = _interests.contains(i);
                    // The theme tints a selected chip (primarySoft), so
                    // its text is the brand green, not white.
                    final fg = on ? scheme.primary : scheme.onSurface;
                    return FilterChip(
                      avatar: AppIcon(interestIcon(i), size: 18, color: fg),
                      label: Text(interestLabel(l10n, i)),
                      labelStyle: text.labelLarge?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                      selected: on,
                      showCheckmark: false,
                      onSelected: (on) => setState(() {
                        on ? _interests.add(i) : _interests.remove(i);
                      }),
                    );
                  }),
              ],
            ),
            const SizedBox(height: AppSizes.groupGap),
            SectionLabel(l10n.radiusTitle),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final km in DiscoverPreferences.radiusOptions)
                    ButtonSegment(value: km, label: Text(l10n.radiusKm(km))),
                ],
                selected: {_radius},
                onSelectionChanged: (s) => setState(() => _radius = s.first),
              ),
            ),
            const SizedBox(height: AppSizes.space32),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    _interests = {};
                    _radius = DiscoverPreferences.defaultRadiusKm;
                  }),
                  child: Text(l10n.resetFilters),
                ),
                const SizedBox(width: AppSizes.space12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(discoverPreferencesProvider.notifier).setFilters(
                            interests: _interests,
                            radiusKm: _radius,
                          );
                      Navigator.pop(context);
                    },
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
