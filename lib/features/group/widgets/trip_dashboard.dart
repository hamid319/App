import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../common/models/group_model.dart';
import '../../../common/utils/expense_split.dart';
import '../../../common/utils/money.dart';
import '../../../common/utils/trip_days.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../logic/packing_controller.dart';
import '../logic/trip_controller.dart';
import 'trip_ui.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';

/// The ways from the trip page into its parts, each with what is in it:
/// the map (days and stops, today's during the trip), the album and the
/// costs (the user's balance), the packing list and the phrases for the
/// country. Replaces a row of tabs.
class TripDashboard extends ConsumerWidget {
  const TripDashboard({super.key, required this.group, required this.uid});

  final GroupModel group;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = group.groupId;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scheme = Theme.of(context).colorScheme;

    // Map: the plan's size, or today's stops while the trip runs.
    final plan = group.tripPlan;
    final days = tripDays(group.tripStart, group.tripEnd);
    final now = DateTime.now();
    final today = days.indexWhere((d) => daysUntil(d, now) == 0);
    final String mapValue, mapNote;
    var mapDay = 0;
    if (plan == null || plan.isEmpty) {
      mapValue = l10n.tripNoPlanTitle;
      mapNote = '';
    } else if (today >= 0 && today < plan.days.length) {
      mapDay = today;
      mapValue = l10n.tripDashToday;
      mapNote = l10n.tripDashStops(plan.days[today].length);
    } else {
      mapValue = l10n.tripDashDays(plan.days.length);
      mapNote = l10n.tripDashStops(plan.allPlaceIds.length);
    }

    // Album: photos so far.
    final entries = ref.watch(tripJournalProvider(id)).value ?? const [];
    final photos = entries.fold(0, (sum, e) => sum + e.photos.length);

    // Costs: the user's balance; alone, what they spent.
    final expenses = ref.watch(tripExpensesProvider(id)).value ?? const [];
    final claims = ref.watch(tripClaimsProvider(id)).value ?? const {};
    final String costLabel, costValue;
    Color? costColor;
    if (group.isSolo) {
      costLabel = l10n.tripSpentSolo;
      costValue = formatCents(
          expenses.fold(0, (sum, e) => sum + e.amountCents), locale);
    } else {
      final mine = computeBalances(expenses,
              members: group.members, claims: claims)[uid] ??
          0;
      costLabel = mine > 0
          ? l10n.tripYouGet
          : mine < 0
              ? l10n.tripYouOwe
              : l10n.tripAllSettled;
      // Sign and color say who owes; the label is for screen readers.
      costValue = mine == 0
          ? '–'
          : '${mine > 0 ? '+' : '−'}${formatCents(mine.abs(), locale)}';
      if (mine != 0) {
        costColor = mine > 0 ? const Color(0xFF0E9F7E) : scheme.error;
      }
    }

    // Packing: the user's share packed; with company, who is ready.
    final packing = ref.watch(packingProgressProvider(id)).value ?? const {};
    final ready =
        group.members.where((m) => packing[m]?.complete ?? false).length;

    // Phrases: the language spoken where the trip goes.
    final country = group.location?.countryCode;
    final book = ref.watch(phraseBookProvider).value;
    final language = country == null ? null : book?.languageForCountry(country);

    Widget pair(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: a),
              const SizedBox(width: AppSizes.space8),
              Expanded(child: b),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Tile(
          icon: AppIcons.map,
          color: const Color(0xFF3B6FD6),
          title: l10n.tripTabMap,
          value: mapValue,
          note: mapNote,
          wide: true,
          onTap: () => context.push('/trip/$id/day/$mapDay'),
        ),
        const SizedBox(height: AppSizes.space8),
        pair(
          _Tile(
            icon: AppIcons.album,
            color: const Color(0xFFD6336C),
            title: l10n.tripTabJournal,
            value: photos == 0
                ? l10n.albumNoPhotos
                : l10n.journalPhotoCount(photos),
            note: '',
            onTap: () => context.push('/trip/$id/journal'),
          ),
          _Tile(
            icon: AppIcons.wallet,
            color: const Color(0xFF0E9F7E),
            title: l10n.tripTabCosts,
            value: costValue,
            note: '',
            valueColor: costColor,
            semanticLabel: '${l10n.tripTabCosts}, $costLabel $costValue',
            tabular: true,
            onTap: () => context.push('/trip/$id/costs'),
          ),
        ),
        const SizedBox(height: AppSizes.space8),
        pair(
          _Tile(
            icon: AppIcons.trips,
            color: const Color(0xFFD9822B),
            title: l10n.packingTitle,
            value: '${packing[uid]?.percent ?? 0} %',
            note: group.isSolo
                ? l10n.tripDashPacked
                : l10n.tripDashReady(ready, group.members.length),
            tabular: true,
            onTap: () => context.push('/trip/$id/packing'),
          ),
          _Tile(
            icon: AppIcons.translate,
            color: const Color(0xFF6E56CF),
            title: l10n.quickPhrases,
            value: language == null
                ? l10n.tripDashPhrasesPick
                : language.name[l10n.localeName] ?? language.nativeName,
            note: '',
            onTap: () => context.push(Uri(path: '/phrases', queryParameters: {
              if (country != null) 'country': country,
            }).toString()),
          ),
        ),
      ],
    );
  }
}

/// One way in: a colored icon, the part's name and what is in it, all in
/// one compact row so the wishlist below stays in view.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.note,
    required this.onTap,
    this.wide = false,
    this.tabular = false,
    this.valueColor,
    this.semanticLabel,
  });

  final AppIconData icon;
  final Color color;
  final String title;
  final String value;
  final String note;
  final VoidCallback onTap;
  final bool wide;
  final bool tabular;
  final Color? valueColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          onTap: onTap,
          child: TripCard(
            padding: const EdgeInsets.fromLTRB(AppSizes.space12,
                AppSizes.space12, AppSizes.space8, AppSizes.space12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  ),
                  child: AppIcon(icon, size: 19, color: color),
                ),
                const SizedBox(width: AppSizes.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(color: muted)),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: value),
                          if (note.isNotEmpty)
                            TextSpan(
                              text: '  $note',
                              style: text.bodySmall?.copyWith(color: muted),
                            ),
                        ]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                            color: valueColor,
                            fontWeight: FontWeight.w700,
                            fontFeatures: tabular
                                ? const [FontFeature.tabularFigures()]
                                : null),
                      ),
                    ],
                  ),
                ),
                if (wide) AppIcon(AppIcons.chevronRight, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
