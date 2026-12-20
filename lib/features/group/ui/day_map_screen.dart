import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../common/models/group_model.dart';
import '../../../common/models/member_location.dart';
import '../../../common/models/place_model.dart';
import '../../../common/models/trip_idea.dart';
import '../../../common/models/trip_plan.dart';
import '../../../common/utils/day_route.dart';
import '../../../common/utils/place_type_labels.dart';
import '../../../common/utils/trip_days.dart';
import '../../../common/widgets/error_view.dart';
import '../../../common/widgets/places_map.dart';
import '../../../core/constants/colors.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/services/maps_launcher.dart';
import '../../../l10n/l10n.dart';
import '../../auth/logic/auth_controller.dart';
import '../logic/group_location_controller.dart';
import '../logic/trip_controller.dart';
import '../widgets/group_location_bar.dart';
import '../widgets/sync_badge.dart';
import '../widgets/trip_steps_card.dart';
import '../widgets/trip_ui.dart';
import '../../../app/theme.dart';
import '../../../common/widgets/app_toast.dart';
import '../../../common/widgets/app_icon.dart';
import '../../../core/constants/sizes.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../common/models/trip_plan_prefs.dart';
import '../../../common/utils/plan_check.dart';
import '../widgets/plan_assistant_sheet.dart';
import '../widgets/plan_tip_card.dart';

/// One day of the trip plan on a map: numbered stops joined in walking
/// order, and a sheet with the day's stops, times and walks.
class DayMapScreen extends ConsumerStatefulWidget {
  const DayMapScreen({super.key, required this.groupId, required this.day});

  final String groupId;
  final int day;

  @override
  ConsumerState<DayMapScreen> createState() => _DayMapScreenState();
}

class _DayMapScreenState extends ConsumerState<DayMapScreen> {
  late int _day = widget.day;
  bool _building = false;

  /// The plan right after a manual change, until the trip stream brings it
  /// back; keeps a dragged stop from jumping back for a frame.
  TripPlan? _local;

  /// [GroupModel.tripPlan]'s updatedAt when [_local] was made; once the
  /// stream has a different one, the stream is current again.
  DateTime? _localBase;

  /// Tips hidden in this visit (by [PlanTip.key]).
  final Set<String> _dismissedTips = {};

  void _edit(GroupModel group, TripPlan next) {
    setState(() {
      _local = next;
      _localBase = group.tripPlan?.updatedAt;
    });
    runTripWrite(
      context,
      () =>
          ref.read(tripActionsProvider.notifier).savePlan(group.groupId, next),
      onError: () {
        if (mounted) setState(() => _local = null);
      },
    );
  }

  String _dayLabel(BuildContext context, GroupModel group, int d) {
    final dates = tripDays(group.tripStart, group.tripEnd);
    return d < dates.length
        ? DateFormat.MMMMEEEEd(Localizations.localeOf(context).toLanguageTag())
            .format(dates[d])
        : context.l10n.tripDayN(d + 1);
  }

  /// A day other than [except], or null when cancelled.
  Future<int?> _pickDay(
      GroupModel group, int dayCount, int except, String title) {
    return showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.space24, 0, AppSizes.space24, AppSizes.space8),
              child: Text(title,
                  style: Theme.of(sheetContext).textTheme.titleMedium),
            ),
            for (var d = 0; d < dayCount; d++)
              if (d != except)
                ListTile(
                  leading: const AppIcon(AppIcons.date),
                  title: Text(_dayLabel(context, group, d)),
                  onTap: () => Navigator.pop(sheetContext, d),
                ),
          ],
        ),
      ),
    );
  }

  Future<void> _moveStop(
      GroupModel group, TripPlan plan, int day, PlaceModel place) async {
    final l10n = context.l10n;
    final to = await _pickDay(group, plan.days.length, day, l10n.dayPlanMoveTo);
    if (to == null || !mounted) return;
    _edit(group, plan.moveToDay(place.id, to));
    showTripSnack(context, l10n.dayPlanMoved(_dayLabel(context, group, to)));
  }

  Future<void> _swapDay(GroupModel group, TripPlan plan, int day) async {
    final l10n = context.l10n;
    final other =
        await _pickDay(group, plan.days.length, day, l10n.dayPlanSwapDay);
    if (other == null || !mounted) return;
    _edit(group, plan.swapDays(day, other));
    showTripSnack(
        context, l10n.dayPlanSwapped(_dayLabel(context, group, other)));
  }

  /// Wishlist places that are on no day yet.
  Future<void> _addStop(GroupModel group, TripPlan plan, int day) async {
    final planned = plan.allPlaceIds.toSet();
    final ideas = <TripIdea>[
      for (final i in ref.read(tripWishlistProvider(group.groupId)).value ??
          const <TripIdea>[])
        if (i.placeId != null && !planned.contains(i.placeId)) i,
    ];
    final placeId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _AddStopSheet(ideas: ideas),
    );
    if (placeId == null || !mounted) return;
    _edit(group, plan.moveToDay(placeId, day));
  }

  /// The most important tip for [day] (or for the whole plan), unless it
  /// was hidden; null when the plan looks good.
  Widget? _tipCard(GroupModel group, TripPlan plan, int day,
      Map<String, PlaceModel> byId, List<String> unplanned) {
    final dates = tripDays(group.tripStart, group.tripEnd);
    final tips = checkPlan(
      plan: plan,
      places: byId,
      unplanned: unplanned,
      dates: dates,
    ).where((t) => !_dismissedTips.contains(t.key));
    final tip = tips.where((t) => t.day == day).firstOrNull ??
        tips.where((t) => t.day < 0).firstOrNull;
    if (tip == null) return null;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lang = Localizations.localeOf(context).languageCode;
    String dayName(int d) => d < dates.length
        ? DateFormat.EEEE(locale).format(dates[d])
        : context.l10n.tripDayN(d + 1);
    final (message, action) = planTipText(
      context,
      tip,
      placeName: (id) => byId[id]?.nameFor(lang) ?? '',
      dayName: dayName,
      weekday: dayName,
      distance: (km) => _distance(context, km),
    );
    return PlanTipCard(
      key: ValueKey(tip.key),
      message: message,
      actionLabel: action,
      onDismiss: () => setState(() => _dismissedTips.add(tip.key)),
      onAction: () {
        final fix = tip.fix;
        if (fix == null) {
          context.push('/trip/${group.groupId}/search');
          return;
        }
        _edit(group, fix);
        context.toast(
          context.l10n.planTipApplied,
          tone: ToastTone.success,
          actionLabel: context.l10n.planTipUndo,
          onAction: () {
            if (mounted) _edit(group, plan);
          },
        );
      },
    );
  }

  Future<void> _replan(GroupModel group) async {
    if (!await confirmReplan(context) || !mounted) return;
    await _build(group);
  }

  Future<void> _build(GroupModel group) async {
    final l10n = context.l10n;
    final ideas =
        ref.read(tripWishlistProvider(widget.groupId)).value ?? const [];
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
    final back = Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: 16,
      child: GlassButton(
        icon: appBackIcon,
        tooltip: l10n.back,
        opacity: 0.82,
        onTap: () => context.canPop()
            ? context.pop()
            : context.go('/trip/${widget.groupId}'),
      ),
    );

    return Scaffold(
      body: trip.when(
        loading: () => WithBackButton(
          fallbackRoute: '/trip/${widget.groupId}',
          child: const Center(child: CircularProgressIndicator.adaptive()),
        ),
        error: (e, _) => WithBackButton(
          fallbackRoute: '/trip/${widget.groupId}',
          child: ErrorView(
            message: userMessage(e, fallback: l10n.errorGeneric, l10n: l10n),
          ),
        ),
        data: (group) {
          if (group == null) {
            return ErrorView(
              message: l10n.groupNotFound,
              onRetry: () => context.go('/trips'),
            );
          }
          if (_local != null && group.tripPlan?.updatedAt != _localBase) {
            _local = null;
          }
          // While the trip is under way the group can see who is where.
          final now = DateTime.now();
          final live = !group.isSolo && ongoingTrip([group], now) != null;
          final others = live
              ? visibleMemberLocations(
                  ref.watch(memberLocationsProvider(group.groupId)).value ??
                      const [],
                  group.members,
                  ref.watch(authControllerProvider).value?.uid ?? '',
                  now,
                )
              : const <MemberLocation>[];
          final locationBar = GroupLocationBar(group: group, locations: others);
          final syncBadge = Positioned(
            top: MediaQuery.paddingOf(context).top + (live ? 110 : 62),
            right: 16,
            child: TripSyncBadge(groupId: widget.groupId),
          );
          final plan = _local ?? group.tripPlan;
          if (plan == null || plan.isEmpty) {
            final ideas =
                ref.watch(tripWishlistProvider(widget.groupId)).value ??
                    const [];
            final uid = ref.watch(authControllerProvider).value?.uid ?? '';
            // Not an error: says what will appear here and how to get there.
            return Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                      16, MediaQuery.paddingOf(context).top + 72, 16, 40),
                  children: [
                    if (live) ...[
                      locationBar,
                      const SizedBox(height: AppSizes.space24)
                    ],
                    EmptyState(
                      title: l10n.tripNoPlanTitle,
                      body: group.isSolo
                          ? l10n.tripMapNoPlanBodySolo
                          : l10n.tripMapNoPlanBody,
                    ),
                    const SizedBox(height: AppSizes.space24),
                    TripStepsCard(
                      group: group,
                      uid: uid,
                      ideas: ideas.length,
                      plannable: ideas.where((i) => i.placeId != null).length,
                      building: _building,
                      onBuildPlan: () => _build(group),
                    ),
                  ],
                ),
                back,
              ],
            );
          }
          final day = _day.clamp(0, plan.days.length - 1);
          // Wishlist places on no day yet, most liked first: the plan
          // check suggests them for quiet days and free room.
          final planned = plan.allPlaceIds.toSet();
          final unplanned = [
            for (final idea
                in ref.watch(tripWishlistProvider(widget.groupId)).value ??
                    const <TripIdea>[])
              if (idea.placeId case final id? when !planned.contains(id)) id,
          ].take(_maxUnplannedChecked).toList();
          final places = ref.watch(tripPlacesProvider(
              placesKey([...plan.allPlaceIds, ...unplanned])));
          final byId = {
            for (final p in places.value ?? const <PlaceModel>[]) p.id: p,
          };
          final tipCard = places.isLoading
              ? null
              : _tipCard(group, plan, day, byId, unplanned);
          final stops = [
            for (final id in plan.days[day])
              if (byId[id] case final p?) p,
          ];
          final people = [
            for (final l in others)
              MapPerson(
                id: l.uid,
                initial: _initial(memberName(ref, l.uid, '')),
                color: AvatarColors.forId(l.uid),
                lat: l.lat,
                lng: l.lng,
              ),
          ];
          final configured = ref.watch(mapsConfiguredProvider).value;
          return Stack(
            children: [
              Positioned.fill(
                child: configured == true &&
                        (stops.isNotEmpty || people.isNotEmpty)
                    ? _DayMap(key: ValueKey(day), stops: stops, people: people)
                    : ColoredBox(
                        color:
                            Theme.of(context).colorScheme.surfaceContainerHigh,
                        child: configured == false
                            ? Align(
                                alignment: const Alignment(0, -0.6),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.all(AppSizes.space32),
                                  child: Text(l10n.mapsNotConfigured,
                                      textAlign: TextAlign.center),
                                ),
                              )
                            : null,
                      ),
              ),
              back,
              if (live)
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 62,
                  left: 16,
                  right: 16,
                  child: locationBar,
                ),
              syncBadge,
              _DaySheet(
                group: group,
                dayCount: plan.days.length,
                day: day,
                stops: stops,
                loading: places.isLoading,
                onDay: (d) => setState(() => _day = d),
                onReorder: (from, to) {
                  // shortcut: assumes every stop of the day is shown; a
                  // place that failed to load can shift the target by one.
                  final index = plan.days[day].indexOf(stops[from].id);
                  _edit(group, plan.reorder(day, index, to));
                },
                onMove: (place) => _moveStop(group, plan, day, place),
                onRemove: (place) => _edit(group, plan.remove(place.id)),
                onAdd: () => _addStop(group, plan, day),
                onSwap: () => _swapDay(group, plan, day),
                onReplan: () => _replan(group),
                tip: tipCard,
                prefs: plan.prefsOrDefault,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Wishlist ideas the plan check looks at for quiet days; more would load
/// many places for little gain.
const int _maxUnplannedChecked = 20;

/// Share of the screen the day sheet covers when it opens; the map keeps
/// its pins, logo and attribution above it. At 0.58 the map was too short
/// for a fit with room for the logo: Mapbox then left the camera unmoved.
const double _sheetStart = 0.52;

/// Mapbox map with numbered pins and the walking order as a line; tapping
/// a pin opens the place.
class _DayMap extends StatelessWidget {
  const _DayMap({super.key, required this.stops, required this.people});

  final List<PlaceModel> stops;
  final List<MapPerson> people;

  @override
  Widget build(BuildContext context) {
    // The sheet covers the lower half; keep the stops above it.
    return PlacesMap(
      places: stops,
      people: people,
      numbered: true,
      bottomInset: MediaQuery.sizeOf(context).height * _sheetStart,
      // Status bar and the floating back button (8 + 44 below the bar).
      topInset: MediaQuery.paddingOf(context).top + 52,
      onTapPlace: (place) => context.push('/place/${place.id}', extra: place),
    );
  }
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({
    required this.group,
    required this.dayCount,
    required this.day,
    required this.stops,
    required this.loading,
    required this.onDay,
    required this.onReorder,
    required this.onMove,
    required this.onRemove,
    required this.onAdd,
    required this.onSwap,
    required this.onReplan,
    this.tip,
    this.prefs = const TripPlanPrefs(),
  });

  final GroupModel group;
  final int dayCount;
  final int day;
  final List<PlaceModel> stops;
  final bool loading;
  final ValueChanged<int> onDay;
  final void Function(int from, int to) onReorder;
  final ValueChanged<PlaceModel> onMove;
  final ValueChanged<PlaceModel> onRemove;
  final VoidCallback onAdd;
  final VoidCallback onSwap;
  final VoidCallback onReplan;

  /// The plan check's tip for this day, shown above the stops.
  final Widget? tip;

  /// The group's answers: start of the day and time at each stop.
  final TripPlanPrefs prefs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dates = tripDays(group.tripStart, group.tripEnd);
    final date = day < dates.length ? dates[day] : null;

    final route = [
      for (final p in stops) RouteStop(id: p.id, lat: p.lat, lng: p.lng),
    ];
    final legsKm = [
      for (var i = 1; i < route.length; i++) legKm(route[i - 1], route[i]),
    ];
    final walks = [for (final km in legsKm) walkingMinutes(km)];
    final totalKm = legsKm.fold(0.0, (a, b) => a + b);
    final totalWalk = walks.fold(0, (a, b) => a + b);
    final starts = stopStartMinutes(
      walks,
      startMinute: prefs.start.minute,
      stayMinutes: prefs.pace.stayMinutes,
    );

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetGrabber(),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date != null
                        ? DateFormat.MMMMEEEEd(locale).format(date)
                        : l10n.tripDayN(day + 1),
                    style: text.headlineSmall,
                  ),
                  const SizedBox(height: AppSizes.space2),
                  Text(
                    // No walk to show with one stop or none.
                    stops.length < 2
                        ? l10n.tripDayStops(stops.length)
                        : l10n.tripDaySummary(
                            stops.length,
                            _distance(context, totalKm),
                            totalWalk,
                          ),
                    style: text.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: l10n.dayPlanOpenRoute,
              child: Material(
                color: scheme.primary.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap:
                      stops.isEmpty ? null : () => _openRoute(context, stops),
                  child: SizedBox.square(
                    dimension: 44,
                    child: AppIcon(AppIcons.walk, color: scheme.primary),
                  ),
                ),
              ),
            ),
            PopupMenuButton<VoidCallback>(
              tooltip: l10n.moreOptions,
              icon: const AppIcon(AppIcons.more),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (dayCount > 1)
                  PopupMenuItem(
                    value: onSwap,
                    child: ListTile(
                      leading: const AppIcon(AppIcons.reorder),
                      title: Text(l10n.dayPlanSwapDay),
                    ),
                  ),
                PopupMenuItem(
                  value: onReplan,
                  child: ListTile(
                    leading: const AppIcon(AppIcons.sparkle),
                    title: Text(l10n.dayPlanReplan),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (dayCount > 1) ...[
          const SizedBox(height: AppSizes.space16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var d = 0; d < dayCount; d++) ...[
                  if (d > 0) const SizedBox(width: AppSizes.space8),
                  _DayChip(
                    label: d < dates.length
                        ? DateFormat.E(locale).format(dates[d])
                        : l10n.tripDayN(d + 1),
                    selected: d == day,
                    onTap: () => onDay(d),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSizes.space16),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          child: tip == null
              ? const SizedBox.shrink()
              : Padding(
                  key: tip!.key,
                  padding: const EdgeInsets.only(bottom: AppSizes.space12),
                  child: tip,
                ),
        ),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(AppSizes.space24),
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else if (stops.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.space16),
            child: Text(
              l10n.tripDayEmpty,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );

    final footer = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSizes.space8),
        TextButton.icon(
          onPressed: loading ? null : onAdd,
          icon: const AppIcon(AppIcons.add, size: 20),
          label: Text(l10n.dayPlanAddStop),
        ),
        if (stops.length > MapsLauncher.maxRouteStops)
          Padding(
            padding: const EdgeInsets.only(top: AppSizes.space12),
            child: Text(l10n.dayPlanRouteCapped,
                style:
                    text.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
      ],
    );

    final shown = loading ? const <PlaceModel>[] : stops;
    return DraggableScrollableSheet(
      initialChildSize: _sheetStart,
      minChildSize: 0.22,
      maxChildSize: 0.92,
      builder: (context, controller) => Padding(
        padding: EdgeInsets.fromLTRB(
            8, 0, 8, 8 + MediaQuery.paddingOf(context).bottom * 0.5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                // Nearly opaque: at 0.86 the map showed through the list.
                color: scheme.surface.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                    width: 0.5),
              ),
              child: ReorderableListView(
                scrollController: controller,
                padding: const EdgeInsets.fromLTRB(
                    AppSizes.space16, 0, AppSizes.space8, AppSizes.space24),
                buildDefaultDragHandles: false,
                header: Padding(
                  padding: const EdgeInsets.only(right: AppSizes.space8),
                  child: header,
                ),
                footer: footer,
                onReorderItem: onReorder,
                // No lifted card look over the frosted sheet.
                proxyDecorator: (child, _, __) =>
                    Material(color: Colors.transparent, child: child),
                children: [
                  for (final (i, place) in shown.indexed)
                    Column(
                      key: ValueKey(place.id),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (i > 0) _WalkLeg(minutes: walks[i - 1]),
                        _StopRow(
                          index: i,
                          place: place,
                          startMinute: starts[i],
                          canMove: dayCount > 1,
                          onMove: () => onMove(place),
                          onRemove: () => onRemove(place),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openRoute(BuildContext context, List<PlaceModel> stops) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await MapsLauncher.openRoute(
          [for (final p in stops) (lat: p.lat, lng: p.lng)]);
    } catch (e) {
      messenger.toast(userMessage(e, fallback: l10n.errorOpenMaps, l10n: l10n),
          tone: ToastTone.error);
    }
  }
}

String _distance(BuildContext context, double km) {
  final l10n = context.l10n;
  if (km < 1) return l10n.distanceMetersValue((km * 1000).round());
  final locale = Localizations.localeOf(context).toLanguageTag();
  return l10n.distanceKmValue(NumberFormat('0.0', locale).format(km));
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? scheme.onSurface : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.space16, vertical: AppSizes.space8),
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? scheme.surface : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.index,
    required this.place,
    required this.startMinute,
    required this.canMove,
    required this.onMove,
    required this.onRemove,
  });

  /// Position in the day, 0-based (shown as number + 1).
  final int index;
  final PlaceModel place;
  final int startMinute;
  final bool canMove;
  final VoidCallback onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: (startMinute ~/ 60) % 24, minute: startMinute % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final types = placeTypeLabels(l10n, place.types);
    final detail = [time, if (types.isNotEmpty) types.first].join(' · ');
    return InkWell(
      onTap: () => context.push('/place/${place.id}', extra: place),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.space4),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration:
                  BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
              child: Text(
                '${index + 1}',
                style: text.labelSmall?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.nameFor(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppSizes.space2),
                  Text(
                    detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            PopupMenuButton<VoidCallback>(
              tooltip: l10n.moreOptions,
              icon: AppIcon(AppIcons.moreVertical,
                  color: scheme.onSurfaceVariant),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (canMove)
                  PopupMenuItem(
                    value: onMove,
                    child: ListTile(
                      leading: const AppIcon(AppIcons.dateRepeat),
                      title: Text(l10n.dayPlanMoveTo),
                    ),
                  ),
                PopupMenuItem(
                  value: onRemove,
                  child: ListTile(
                    leading: const AppIcon(AppIcons.removeCircle),
                    title: Text(l10n.dayPlanRemove),
                  ),
                ),
              ],
            ),
            ReorderableDragStartListener(
              index: index,
              child: Tooltip(
                message: l10n.dayPlanDrag,
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.space8),
                  child: AppIcon(AppIcons.drag, color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wishlist places not on any day yet; returns the chosen place id.
class _AddStopSheet extends ConsumerWidget {
  const _AddStopSheet({required this.ideas});

  final List<TripIdea> ideas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    // Swipe matches have no title of their own; their name is the place's.
    final places = ref
            .watch(tripPlacesProvider(
                placesKey([for (final i in ideas) i.placeId!])))
            .value ??
        const <PlaceModel>[];
    final byId = {for (final p in places) p.id: p};
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSizes.space24, 0, AppSizes.space24, AppSizes.space8),
              child: Text(l10n.dayPlanAddStop,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            if (ideas.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.space24,
                    AppSizes.space8, AppSizes.space24, AppSizes.space24),
                child: Text(l10n.dayPlanAddNone),
              ),
            for (final idea in ideas)
              ListTile(
                leading: const AppIcon(AppIcons.place),
                title: Text(byId[idea.placeId]?.nameFor(lang) ??
                    (idea.title.isNotEmpty ? idea.title : '…')),
                onTap: () => Navigator.pop(context, idea.placeId),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dashed connector between two stops with the walking time.
class _WalkLeg extends StatelessWidget {
  const _WalkLeg({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: 24,
      child: Row(
        children: [
          CustomPaint(
            size: const Size(28, 24),
            painter: _DashPainter(scheme.outlineVariant),
          ),
          const SizedBox(width: 12),
          Text(
            context.l10n.tripWalkMinutes(minutes),
            style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final x = size.width / 2;
    for (var y = 0.0; y < size.height; y += 6) {
      canvas.drawLine(
          Offset(x, y), Offset(x, math.min(y + 3, size.height)), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

String _initial(String name) =>
    name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
