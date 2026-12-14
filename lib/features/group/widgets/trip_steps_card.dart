import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../common/models/group_model.dart';
import '../../../common/utils/suitcase_progress.dart';
import '../../../common/widgets/suitcase_view.dart';
import '../../../core/constants/sizes.dart';
import '../../../l10n/l10n.dart';
import '../logic/trip_controller.dart';
import 'trip_members_sheet.dart';
import 'trip_next_steps.dart';
import 'trip_ui.dart';
import '../../../common/widgets/app_icon.dart';

/// "How this trip works": the planning steps in order (swipe, fill the
/// wishlist, create the day plan), each with what it does, and one button
/// for the step that is due. Inviting friends is shown as optional, so a
/// trip planned alone is not stuck on it. Uses only data the trip screens
/// already load.
class TripStepsCard extends ConsumerWidget {
  const TripStepsCard({
    super.key,
    required this.group,
    required this.uid,
    required this.ideas,
    required this.plannable,
    required this.onBuildPlan,
    this.building = false,
  });

  final GroupModel group;
  final String uid;

  /// Wishlist entries, and how many of them have a place (can be planned).
  final int ideas;
  final int plannable;

  final VoidCallback onBuildPlan;
  final bool building;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final id = group.groupId;
    final swiped = (ref.watch(tripSwipesProvider(id)).value ?? const [])
        .any((s) => s.uid == uid && s.votes.isNotEmpty);
    final steps = tripPacking(
      members: group.members.length,
      swiped: swiped,
      ideas: ideas,
      hasDayPlan: !(group.tripPlan?.isEmpty ?? true),
    );
    const core = [
      TripPackStep.swipe,
      TripPackStep.wishlist,
      TripPackStep.dayPlan,
    ];
    final current = core.where((s) => !steps[s]!).firstOrNull;
    final needsDates = group.tripStart == null && group.ownerUid == uid;
    final solo = group.isSolo;
    final done = core.where((s) => steps[s]!).length;

    if (current == null) {
      return _Done(
        showInvite: !steps[TripPackStep.friends]!,
        onInvite: () => copyTripInvite(context, group),
      );
    }

    Widget step(TripPackStep s, int number) {
      final isCurrent = s == current;
      final (title, body, button, onPressed) = switch (s) {
        TripPackStep.swipe => (
            l10n.tripStepSwipeTitle,
            solo ? l10n.tripGuideSwipeBodySolo : l10n.tripGuideSwipeBody,
            l10n.tripStepSwipeButton,
            () => context.push('/trip/$id/swipe'),
          ),
        TripPackStep.wishlist => (
            l10n.tripStepWishlistTitle,
            solo ? l10n.tripStepWishlistBodySolo : l10n.tripStepWishlistBody,
            l10n.tripStepWishlistButton,
            () => context.push('/trip/$id/search'),
          ),
        // Without dates the plan has a single day; the owner sets them first.
        TripPackStep.dayPlan when needsDates => (
            l10n.tripStepPlanTitle,
            solo
                ? l10n.tripStepPlanNeedsDatesSolo
                : l10n.tripStepPlanNeedsDates,
            l10n.tripStepDates,
            () => pickTripDates(context, ref, group),
          ),
        TripPackStep.dayPlan => (
            l10n.tripStepPlanTitle,
            solo ? l10n.tripStepPlanBodySolo : l10n.tripStepPlanBody,
            l10n.tripBuildPlan(plannable),
            plannable == 0 ? null : onBuildPlan,
          ),
        TripPackStep.friends => (
            l10n.tripStepFriendsTitle,
            l10n.tripStepFriendsBody,
            l10n.tripInvite,
            () => copyTripInvite(context, group),
          ),
      };
      return _StepRow(
        number: number,
        title: title,
        done: steps[s]!,
        current: isCurrent,
        optional: s == TripPackStep.friends,
        body: isCurrent || s == TripPackStep.friends ? body : null,
        button: isCurrent ? button : null,
        secondary: s == TripPackStep.friends && !steps[s]! ? button : null,
        onPressed: onPressed,
        loading: isCurrent && s == TripPackStep.dayPlan && building,
        // Ideas with a place can be planned before the wishlist has three.
        early: !isCurrent || plannable == 0
            ? null
            : s == TripPackStep.wishlist && !needsDates
                ? (l10n.tripStepPlanEarly, onBuildPlan)
                : s == TripPackStep.dayPlan && needsDates
                    ? (l10n.tripStepPlanOneDay, onBuildPlan)
                    : null,
      );
    }

    return InsetGroup(
      separatorIndent: 56,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.space12, AppSizes.space12,
              AppSizes.space16, AppSizes.space12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 40,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: done / core.length),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  builder: (_, p, __) => CustomPaint(
                    painter: SuitcasePainter(handleOut: p),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.space12),
              Expanded(
                child: Text(
                    solo ? l10n.tripStepsTitleSolo : l10n.tripStepsTitle,
                    style: text.titleMedium),
              ),
              Text(
                l10n.tripStepsProgress(done, core.length),
                style:
                    text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        step(TripPackStep.swipe, 1),
        step(TripPackStep.wishlist, 2),
        step(TripPackStep.dayPlan, 3),
        if (!steps[TripPackStep.friends]!) step(TripPackStep.friends, 0),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.done,
    required this.current,
    required this.optional,
    required this.onPressed,
    this.body,
    this.button,
    this.secondary,
    this.loading = false,
    this.early,
  });

  /// 1-based position; 0 for the optional step (shows an icon instead).
  final int number;
  final String title;
  final bool done;
  final bool current;
  final bool optional;
  final String? body;
  final String? button;
  final String? secondary;
  final VoidCallback? onPressed;
  final bool loading;
  final (String, VoidCallback)? early;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final muted = !current && !optional;

    final Widget badge = done
        ? AppIcon(AppIcons.done, color: scheme.primary, size: 28)
        : number == 0
            ? AppIcon(AppIcons.invite, color: scheme.onSurfaceVariant, size: 24)
            : Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current ? scheme.primary : null,
                  border: current
                      ? null
                      : Border.all(color: scheme.outlineVariant, width: 1.5),
                ),
                child: Text(
                  '$number',
                  style: text.labelLarge?.copyWith(
                    color: current ? scheme.onPrimary : scheme.onSurfaceVariant,
                  ),
                ),
              );

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.space16, AppSizes.space12,
          AppSizes.space16, AppSizes.space12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 28, child: Center(child: badge)),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: (current ? text.titleSmall : text.bodyLarge)
                            ?.copyWith(
                          color: muted && !done
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (optional) ...[
                      const SizedBox(width: AppSizes.space8),
                      Text(l10n.tripStepsOptional,
                          style: text.labelSmall
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ],
                ),
                if (body != null) ...[
                  const SizedBox(height: AppSizes.space4),
                  Text(body!,
                      style: text.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
                if (button != null) ...[
                  const SizedBox(height: AppSizes.space12),
                  FilledButton(
                    onPressed: loading ? null : onPressed,
                    child: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2))
                        : Text(button!),
                  ),
                ],
                if (early case (final label, final onTap)?)
                  TextButton(onPressed: onTap, child: Text(label)),
                if (secondary != null) ...[
                  const SizedBox(height: AppSizes.space4),
                  OutlinedButton(onPressed: onPressed, child: Text(secondary!)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// All steps done: a small green banner, since the map tile above already
/// leads to the plan. Inviting stays here until someone joins.
class _Done extends StatelessWidget {
  const _Done({required this.showInvite, required this.onInvite});

  final bool showInvite;
  final VoidCallback onInvite;

  static const _green = Color(0xFF0E9F7E);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSizes.space12, AppSizes.space12,
          AppSizes.space12, AppSizes.space12),
      decoration: BoxDecoration(
        color: _green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                const BoxDecoration(color: _green, shape: BoxShape.circle),
            child: const AppIcon(AppIcons.check, color: Colors.white, size: 22),
          ),
          const SizedBox(width: AppSizes.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.tripStepsDoneTitle,
                    style: text.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(l10n.tripStepsDoneSub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (showInvite)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
                // The app theme makes filled buttons full width.
                minimumSize: const Size(0, 40),
              ),
              onPressed: onInvite,
              icon: const AppIcon(AppIcons.invite, size: 18),
              label: Text(l10n.tripInvite),
            ),
        ],
      ),
    );
  }
}
