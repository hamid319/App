import 'dart:async';

import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../common/models/group_model.dart';
import '../../../common/models/place_model.dart';
import '../../../common/models/trip_idea.dart';
import '../../../common/models/trip_poll.dart';
import '../../../common/utils/group_swipes.dart';
import '../../../common/utils/passport_stamps.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/widgets/place_photo.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/services/link_launcher.dart';
import '../../../l10n/l10n.dart';
import '../../../main_providers.dart';
import '../../auth/logic/auth_controller.dart';
import '../logic/group_controller.dart';
import '../logic/trip_controller.dart';
import '../widgets/idea_sheet.dart';
import '../widgets/poll_sheet.dart';
import '../widgets/sync_badge.dart';
import '../widgets/trip_dashboard.dart';
import '../widgets/trip_steps_card.dart';
import '../widgets/trip_members_sheet.dart';
import '../widgets/trip_ui.dart';
import '../../../common/widgets/confirm_dialog.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';
import '../../../common/models/trip_plan_prefs.dart';
import '../widgets/plan_assistant_sheet.dart';
import '../../../common/utils/trip_days.dart';

/// The segments of a trip.
/// A trip's plan: polls, the wishlist and the way into the day plan.
class TripDetailScreen extends ConsumerStatefulWidget {
  const TripDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen> {
  bool _building = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // The swipe session flows work on the selected group.
    Future.microtask(() {
      if (!mounted) return;
      ref.read(selectedGroupIdProvider.notifier).updateState(widget.groupId);
    });
  }

  Future<void> _buildPlan(GroupModel group, List<TripIdea> ideas) async {
    final l10n = context.l10n;
    if (!(group.tripPlan?.isEmpty ?? true) && !await confirmReplan(context)) {
      return;
    }
    if (!mounted) return;
    final prefs = await showPlanAssistant(
      context,
      initial: group.tripPlan?.prefsOrDefault ?? const TripPlanPrefs(),
      dayCount: tripDayCount(group.tripStart, group.tripEnd),
    );
    if (prefs == null || !mounted) return;
    setState(() => _building = true);
    try {
      await ref
          .read(tripActionsProvider.notifier)
          .buildPlan(group, ideas, prefs: prefs);
      if (mounted) unawaited(context.push('/trip/${group.groupId}/day/0'));
    } catch (e) {
      if (mounted) {
        showTripSnack(context,
            userMessage(e, fallback: l10n.errorSaveDayPlan, l10n: l10n),
            error: true);
      }
    } finally {
      if (mounted) setState(() => _building = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trip = ref.watch(tripProvider(widget.groupId));
    final uid = ref.watch(authControllerProvider).value?.uid ?? '';

    return Scaffold(
      body: trip.when(
        loading: () => WithBackButton(
          fallbackRoute: '/trips',
          child: const Center(child: CircularProgressIndicator.adaptive()),
        ),
        error: (e, _) => WithBackButton(
          fallbackRoute: '/trips',
          child: ErrorView(
            message: userMessage(e, fallback: l10n.errorLoadGroups, l10n: l10n),
            onRetry: () => ref.invalidate(userGroupsProvider),
          ),
        ),
        data: (group) {
          if (group == null) {
            return ErrorView(
              message: l10n.groupNotFound,
              onRetry: () => context.go('/trips'),
            );
          }
          final ideas =
              ref.watch(tripWishlistProvider(widget.groupId)).value ?? const [];
          return Stack(
            children: [
              _PlanBody(
                group: group,
                uid: uid,
                ideas: ideas,
                building: _building,
                onBuildPlan: () => _buildPlan(group, ideas),
                controller: _scroll,
              ),
              _StickyTripBar(group: group, controller: _scroll),
            ],
          );
        },
      ),
    );
  }
}

class _PlanBody extends ConsumerWidget {
  const _PlanBody({
    required this.group,
    required this.uid,
    required this.ideas,
    required this.building,
    required this.onBuildPlan,
    required this.controller,
  });

  final GroupModel group;
  final String uid;
  final List<TripIdea> ideas;
  final bool building;
  final VoidCallback onBuildPlan;
  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final polls =
        ref.watch(tripPollsProvider(group.groupId)).value ?? const <TripPoll>[];
    final names = [
      for (final (i, id) in group.members.indexed)
        id == uid
            ? memberName(ref, id, l10n.tripYou)
            : memberName(ref, id, l10n.memberFallback(i + 1)),
    ];
    final subtitle = [
      tripDatesLabel(context, group),
      names.join(', '),
    ].whereType<String>().join(' · ');
    final topPadding = MediaQuery.paddingOf(context).top;

    return ListView(
      controller: controller,
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TripCover(group: group),
              Positioned(
                top: topPadding + 8,
                left: 16,
                child: GlassButton(
                  icon: appBackIcon,
                  tooltip: l10n.back,
                  onTap: () =>
                      context.canPop() ? context.pop() : context.go('/trips'),
                ),
              ),
              Positioned(
                top: topPadding + 8,
                right: 16,
                child: Row(
                  children: [
                    GlassButton(
                      icon: AppIcons.invite,
                      tooltip: l10n.tripInviteFriends,
                      // Alone, the steps card has the big invite button.
                      label: group.isSolo ? null : l10n.tripInvite,
                      onTap: () => copyTripInvite(context, group),
                    ),
                    const SizedBox(width: 8),
                    GlassButton(
                      icon: AppIcons.more,
                      tooltip: l10n.moreOptions,
                      onTap: () => showTripActions(context, ref, group, uid),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: Container(
            decoration: BoxDecoration(
              color: context.swipeColors.sheet,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSizes.radiusLg)),
            ),
            padding: const EdgeInsets.fromLTRB(
                AppSizes.space16, AppSizes.space16, AppSizes.space16, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(group.groupName ?? l10n.unnamedGroup,
                          style: text.headlineMedium),
                    ),
                    TripSyncBadge(groupId: group.groupId),
                  ],
                ),
                const SizedBox(height: AppSizes.space2),
                InkWell(
                  onTap: () => showTripMembersSheet(context, group, uid),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          subtitle,
                          style: text.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      AppIcon(AppIcons.chevronRight,
                          size: 18, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.space16),
                // Into the map, the journal and the costs.
                TripDashboard(group: group, uid: uid),
                const SizedBox(height: AppSizes.space16),
                // What to do, in order: swipe, wishlist, day plan.
                TripStepsCard(
                  group: group,
                  uid: uid,
                  ideas: ideas.length,
                  plannable: ideas.where((i) => i.placeId != null).length,
                  building: building,
                  onBuildPlan: onBuildPlan,
                ),
                const SizedBox(height: AppSizes.space24),
                TripSectionHeader(
                  l10n.tripWishlist,
                  action: l10n.tripAddIdea,
                  onAction: () => showIdeaSheet(context, group),
                ),
                const SizedBox(height: AppSizes.space8),
                _AddIdeas(group: group, uid: uid),
                const SizedBox(height: AppSizes.space8),
                _Wishlist(group: group, uid: uid, ideas: ideas),
                const SizedBox(height: AppSizes.space16),
                for (final poll in polls) ...[
                  _PollCard(group: group, poll: poll, uid: uid),
                  const SizedBox(height: AppSizes.space12),
                ],
                // Polls need others to vote; alone only older ones show.
                if (!group.isSolo)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => showPollSheet(context, group.groupId),
                      icon: const AppIcon(AppIcons.vote, size: 20),
                      label: Text(l10n.tripNewPoll),
                    ),
                  ),
                // The passport stamp is a bonus, so it waits at the end.
                if (_canCheckIn(group)) ...[
                  const SizedBox(height: AppSizes.space16),
                  InsetGroup(children: [_CheckInRow(group: group)]),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Back and the trip name, pinned once the cover has scrolled away, so
/// they stay in reach on a long plan.
class _StickyTripBar extends StatelessWidget {
  const _StickyTripBar({required this.group, required this.controller});

  final GroupModel group;
  final ScrollController controller;

  /// Scroll offset from which the cover has left the screen.
  static const double showFrom = 190;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final visible = controller.hasClients && controller.offset > showFrom;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: !visible
              ? const SizedBox.shrink()
              : Material(
                  color: context.swipeColors.sheet,
                  elevation: 2,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(AppSizes.space4, 0,
                          AppSizes.space16, AppSizes.space12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: AppIcon(appBackIcon),
                                tooltip: l10n.back,
                                onPressed: () => context.canPop()
                                    ? context.pop()
                                    : context.go('/trips'),
                              ),
                              Expanded(
                                child: Text(
                                  group.groupName ?? l10n.unnamedGroup,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _PollCard extends ConsumerWidget {
  const _PollCard({required this.group, required this.poll, required this.uid});

  final GroupModel group;
  final TripPoll poll;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final voters = poll.voterCount;
    final mine = poll.voteOf(uid);
    var top = 0;
    for (final o in poll.options) {
      final v = poll.votesFor(o.id);
      if (v > top) top = v;
    }

    void vote(String optionId) {
      final actions = ref.read(tripActionsProvider.notifier);
      runTripWrite(context, () => actions.vote(group.groupId, poll, optionId));
    }

    return TripCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(poll.question, style: text.titleMedium)),
              const SizedBox(width: AppSizes.space8),
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.space4),
                child: Text(
                  poll.closed
                      ? l10n.tripPollClosed
                      : l10n.tripPollVoted(voters, group.members.length),
                  style:
                      text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (poll.createdBy == uid)
                SizedBox(
                  height: 24,
                  width: 32,
                  child: PopupMenuButton<bool>(
                    padding: EdgeInsets.zero,
                    tooltip: l10n.moreOptions,
                    icon: AppIcon(AppIcons.more,
                        size: 20, color: scheme.onSurfaceVariant),
                    onSelected: (close) {
                      final actions = ref.read(tripActionsProvider.notifier);
                      runTripWrite(
                          context,
                          () => actions.setPollClosed(
                              group.groupId, poll.id, close));
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: !poll.closed,
                        child: Text(poll.closed
                            ? l10n.tripPollReopen
                            : l10n.tripPollClose),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.space12),
          for (final (i, option) in poll.options.indexed) ...[
            if (i > 0) const SizedBox(height: AppSizes.space8),
            _PollOptionBar(
              label: option.label,
              votes: poll.votesFor(option.id),
              fraction: voters == 0 ? 0 : poll.votesFor(option.id) / voters,
              leading: top > 0 && poll.votesFor(option.id) == top,
              mine: mine == option.id,
              onTap: poll.closed ? null : () => vote(option.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _PollOptionBar extends StatelessWidget {
  const _PollOptionBar({
    required this.label,
    required this.votes,
    required this.fraction,
    required this.leading,
    required this.mine,
    required this.onTap,
  });

  final String label;
  final int votes;
  final double fraction;
  final bool leading;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fill = leading
        ? scheme.primary.withValues(alpha: 0.16)
        : scheme.surfaceContainerHigh;
    return Semantics(
      button: onTap != null,
      selected: mine,
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Stack(
              children: [
                FractionallySizedBox(
                  widthFactor: fraction.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: ColoredBox(color: fill),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      if (mine) ...[
                        AppIcon(AppIcons.done, size: 16, color: scheme.primary),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                              fontWeight:
                                  leading ? FontWeight.w600 : FontWeight.w400),
                        ),
                      ),
                      Text(
                        '$votes',
                        style: text.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: leading
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Wishlist extends ConsumerStatefulWidget {
  const _Wishlist(
      {required this.group, required this.uid, required this.ideas});

  final GroupModel group;
  final String uid;
  final List<TripIdea> ideas;

  @override
  ConsumerState<_Wishlist> createState() => _WishlistState();
}

class _WishlistState extends ConsumerState<_Wishlist> {
  /// Ideas shown before "show all", so the page stays short.
  static const _collapsedCount = 5;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final uid = widget.uid;
    final ideas = widget.ideas;
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    if (ideas.isEmpty) {
      return TripCard(
        child: Row(
          children: [
            AppIcon(AppIcons.tip, color: scheme.primary),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Text(
                  (widget.group.isSolo
                      ? l10n.tripWishlistEmptySolo
                      : l10n.tripWishlistEmpty),
                  style: text.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ],
        ),
      );
    }
    final ids = [
      for (final i in ideas)
        if (i.placeId != null) i.placeId!,
    ];
    final places = ref.watch(tripPlacesProvider(placesKey(ids))).value ??
        const <PlaceModel>[];
    final byId = {for (final p in places) p.id: p};
    final collapsible = ideas.length > _collapsedCount;
    final shown =
        collapsible && !_expanded ? ideas.take(_collapsedCount) : ideas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsetGroup(
          separatorIndent: 14 + 48 + 12,
          children: [
            for (final idea in shown)
              _IdeaRow(
                group: group,
                idea: idea,
                place: byId[idea.placeId],
                uid: uid,
              ),
          ],
        ),
        if (collapsible)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded
                ? l10n.wishlistShowLess
                : l10n.wishlistShowAll(ideas.length)),
          ),
      ],
    );
  }
}

class _IdeaRow extends ConsumerWidget {
  const _IdeaRow({
    required this.group,
    required this.idea,
    required this.place,
    required this.uid,
  });

  final GroupModel group;
  final TripIdea idea;
  final PlaceModel? place;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final author = idea.addedBy == uid
        ? l10n.tripIdeaByYou
        : l10n.tripIdeaBy(memberName(ref, idea.addedBy, l10n.userFallbackName));
    final subtitle = [
      author,
      switch (idea.source) {
        IdeaSource.swipe => l10n.tripIdeaFromSwipe,
        IdeaSource.link => l10n.tripIdeaFromLink,
        IdeaSource.manual => null,
      },
    ].whereType<String>().join(' · ');
    final liked = idea.isLikedBy(uid);
    final placeModel = place;

    void open() {
      if (idea.placeId != null) {
        context.push('/place/${idea.placeId}');
      } else if (idea.source == IdeaSource.link) {
        LinkLauncher.open(idea.title).catchError((_) {});
      }
    }

    Future<void> delete() async {
      final ok = await confirmDialog(context,
          title: l10n.tripIdeaDeleteTitle,
          body: idea.title,
          confirm: l10n.delete,
          destructive: true);
      if (ok && context.mounted) {
        final actions = ref.read(tripActionsProvider.notifier);
        runTripWrite(context, () => actions.deleteIdea(group.groupId, idea.id));
      }
    }

    return InkWell(
      onTap: open,
      // A swipe match has no idea document to delete; a veto removes it.
      onLongPress:
          idea.addedBy == uid && !isSwipeMatchIdea(idea) ? delete : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.space16, vertical: AppSizes.space12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: SizedBox.square(
                dimension: 48,
                child: placeModel != null
                    ? PlacePhoto(place: placeModel)
                    : ColoredBox(
                        color: scheme.surfaceContainerHigh,
                        child: AppIcon(
                          idea.source == IdeaSource.link
                              ? AppIcons.link
                              : AppIcons.tip,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    placeModel?.nameFor(lang) ?? idea.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppSizes.space2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.space8),
            Semantics(
              button: true,
              selected: liked,
              label: l10n.tripLikeIdea,
              child: Material(
                color: liked
                    ? context.swipeColors.like.withValues(alpha: 0.12)
                    : scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  onTap: () {
                    final actions = ref.read(tripActionsProvider.notifier);
                    runTripWrite(
                        context, () => actions.toggleLike(group.groupId, idea));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.space12,
                        vertical: AppSizes.space4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          liked ? AppIcons.heartFilled : AppIcons.heart,
                          size: 16,
                          // A liked heart is red, as everywhere else.
                          color: liked
                              ? context.swipeColors.like
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSizes.space4),
                        Text(
                          '${idea.likes}',
                          style: text.labelLarge?.copyWith(
                            fontSize: 14,
                            color: liked
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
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

/// Shortcuts under the segments, so they stay in reach however long the
/// wishlist gets: group swipe, search, day plan, phrasebook and members.
/// The two ways to add places to the wishlist besides "+ Idea": the
/// trip's swipe deck (with the number of places left to swipe) and search.
class _AddIdeas extends ConsumerWidget {
  const _AddIdeas({required this.group, required this.uid});

  final GroupModel group;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final id = group.groupId;
    final places = ref.watch(tripSwipeBadgePlacesProvider(id)).value;
    final mine = (ref.watch(tripSwipesProvider(id)).value ?? const [])
        .where((m) => m.uid == uid)
        .firstOrNull;
    final left = places == null
        ? 0
        : places.where((p) => !(mine?.votes.containsKey(p.id) ?? false)).length;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/trip/$id/swipe'),
            icon: const AppIcon(AppIcons.swipe, size: 20),
            // The count sits beside the label: on the icon it covered it.
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(l10n.quickSwipe)),
                if (left > 0) ...[
                  const SizedBox(width: AppSizes.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.space8, vertical: AppSizes.space2),
                    decoration: BoxDecoration(
                      // Brand colour, not alert red: a count, not a warning.
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Text(
                      '$left',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSizes.space8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push('/trip/$id/search'),
            icon: const AppIcon(AppIcons.search, size: 20),
            label: Text(l10n.quickSearch),
          ),
        ),
      ],
    );
  }
}

/// The packing list: the user's own progress and who is ready.
bool _canCheckIn(GroupModel group) {
  final place = group.location;
  return place != null &&
      (place.lat != 0 || place.lng != 0) &&
      isTripNow(group, DateTime.now());
}

/// During the trip: check in on site for the city's passport stamp.
class _CheckInRow extends ConsumerStatefulWidget {
  const _CheckInRow({required this.group});

  final GroupModel group;

  @override
  ConsumerState<_CheckInRow> createState() => _CheckInRowState();
}

class _CheckInRowState extends ConsumerState<_CheckInRow> {
  bool _busy = false;

  Future<void> _checkIn() async {
    final l10n = context.l10n;
    final city = widget.group.location!.cityNameFor(l10n.localeName);
    setState(() => _busy = true);
    try {
      final km =
          await ref.read(tripActionsProvider.notifier).checkIn(widget.group);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      showTripSnack(context,
          km == null ? l10n.checkInDone(city) : l10n.checkInTooFar(km, city));
    } catch (_) {
      // No permission, location off or no fix in time.
      if (mounted) showTripSnack(context, l10n.checkInNoLocation, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = widget.group.location!;
    final done = ref.watch(checkInsProvider).value?[stampKey(place)] != null;
    return _ActionRow(
      icon: done ? AppIcons.verified : AppIcons.stamp,
      title: done ? l10n.checkInStamped : l10n.checkInTitle,
      subtitle: done
          ? l10n.checkInOpenPass
          : l10n.checkInSubtitle(place.cityNameFor(l10n.localeName)),
      trailing: _busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator.adaptive(strokeWidth: 2))
          : null,
      onTap: _busy ? null : (done ? () => context.push('/passport') : _checkIn),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  final AppIconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final enabled = onTap != null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.space16, vertical: AppSizes.space12),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: AppIcon(icon,
                  color: enabled ? scheme.primary : scheme.onSurfaceVariant),
            ),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: text.bodyLarge?.copyWith(
                          color: enabled
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: text.labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppSizes.space8)
            ],
            if (enabled)
              AppIcon(AppIcons.chevronRight, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
