import 'package:flutter/material.dart';

import '../../../common/utils/plan_check.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';

/// The sentence and the button label of [tip]. [placeName] gives a place's
/// name by id, [dayName] a day's name ("Saturday") by index, [weekday] the
/// weekday of a plan day for the opening hours tip, [distance] a formatted
/// distance.
(String, String) planTipText(
  BuildContext context,
  PlanTip tip, {
  required String Function(String id) placeName,
  required String Function(int day) dayName,
  required String Function(int day) weekday,
  required String Function(double km) distance,
}) {
  final l10n = context.l10n;
  final place = tip.placeId == null ? '' : placeName(tip.placeId!);
  final other = tip.otherDay == null ? '' : dayName(tip.otherDay!);
  return switch (tip.kind) {
    PlanTipKind.closed => (
        l10n.planTipClosed(place, weekday(tip.day)),
        l10n.planTipMoveTo(other),
      ),
    PlanTipKind.full => (
        l10n.planTipFull(tip.count, distance(tip.km)),
        l10n.planTipMoveOne(place, other),
      ),
    PlanTipKind.unbalanced => (
        l10n.planTipUnbalanced(tip.count, other, tip.otherCount),
        l10n.planTipBalance(place),
      ),
    PlanTipKind.longWalk => (
        l10n.planTipLongWalk(
            place, placeName(tip.otherPlaceId ?? ''), tip.minutes),
        l10n.planTipReorder,
      ),
    PlanTipKind.quiet => (
        tip.count == 0
            ? l10n.planTipQuietEmpty(place)
            : l10n.planTipQuiet(place, tip.minutes),
        l10n.planTipAdd,
      ),
    PlanTipKind.quietSearch => (l10n.planTipQuietSearch, l10n.planTipSearch),
    PlanTipKind.unplanned => (
        l10n.planTipUnplanned(tip.count),
        l10n.planTipPlanIn,
      ),
  };
}

/// One tip in the day sheet: a light bulb, the sentence, the button that
/// fixes it, and a way to hide it. Appears and leaves with a short fade.
class PlanTipCard extends StatelessWidget {
  const PlanTipCard({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.onDismiss,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSizes.space16, AppSizes.space12, AppSizes.space4, AppSizes.space8),
      decoration: BoxDecoration(
        color: BrandColors.lime.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.space2),
                child: AppIcon(AppIcons.tip, size: 20, color: scheme.primary),
              ),
              const SizedBox(width: AppSizes.space12),
              Expanded(
                child: Text(message,
                    style: text.bodyMedium?.copyWith(color: scheme.onSurface)),
              ),
              IconButton(
                tooltip: l10n.planTipDismiss,
                visualDensity: VisualDensity.compact,
                onPressed: onDismiss,
                icon: AppIcon(AppIcons.close,
                    size: 18, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: AppSizes.space24),
            child: TextButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ),
        ],
      ),
    );
  }
}
