import 'package:meta/meta.dart';

import '../models/interest.dart';
import '../models/place_model.dart';
import '../models/trip_plan.dart';
import 'day_route.dart';

/// Restaurants, cafés and beer gardens: the stops the plan assistant can
/// put at midday.
bool isFoodPlace(PlaceModel p) =>
    p.types.any((t) => Interest.food.placeTypes.contains(t));

/// What a tip is about, most important first.
enum PlanTipKind {
  /// A stop is closed on its day (opening hours).
  closed,

  /// More stops or more walking than the pace allows.
  full,

  /// One day has much less than another.
  unbalanced,

  /// A long walk between two stops that a better order shortens.
  longWalk,

  /// A day with one stop or none, and a wishlist idea close by.
  quiet,

  /// A day with one stop or none and nothing to add: look around.
  quietSearch,

  /// Wishlist ideas that are on no day yet, and there is room.
  unplanned,
}

/// One tip on the day plan. Applying it means saving [fix] (null for
/// [PlanTipKind.quietSearch], which opens the place search instead).
@immutable
class PlanTip {
  const PlanTip({
    required this.kind,
    required this.day,
    this.fix,
    this.placeId,
    this.otherPlaceId,
    this.otherDay,
    this.count = 0,
    this.otherCount = 0,
    this.minutes = 0,
    this.km = 0,
  });

  final PlanTipKind kind;

  /// The day the tip is about (where it is shown).
  final int day;
  final TripPlan? fix;

  /// The place it is about; for [PlanTipKind.longWalk] the start of the
  /// walk and [otherPlaceId] its end.
  final String? placeId;
  final String? otherPlaceId;

  /// Where a stop goes, or the day compared with.
  final int? otherDay;
  final int count;
  final int otherCount;
  final int minutes;
  final double km;

  /// Stable while the plan does not change: dismissed tips stay away.
  String get key => '${kind.name}:$day:$placeId:$otherDay:$count';
}

/// A walk longer than this between two stops gets a tip, if a better order
/// helps.
const double longWalkKm = 3;

/// A wishlist idea suggested for a quiet day is at most this far from the
/// day's stop (about 40 minutes on foot).
const double quietSuggestKm = 3;

/// Tips for [plan], most important first.
///
/// [places] has the coordinates and opening hours of the planned places and
/// of the wishlist ideas in [unplanned] (place ids on no day, most liked
/// first). [dates] are the trip days (empty without dates: no opening
/// hours check). Everything runs on the device from data the day map has
/// already loaded.
List<PlanTip> checkPlan({
  required TripPlan plan,
  required Map<String, PlaceModel> places,
  List<String> unplanned = const [],
  List<DateTime> dates = const [],
}) {
  final prefs = plan.prefsOrDefault;
  final days = plan.days;
  final tips = <PlanTip>[];
  RouteStop? stop(String id) => switch (places[id]) {
        final p? => RouteStop(id: p.id, lat: p.lat, lng: p.lng),
        null => null,
      };
  final plannedStops = [
    for (final d in days)
      for (final id in d)
        if (stop(id) case final s?) s,
  ];
  // Ideas in another city (a wishlist can hold places of an older trip)
  // are never suggested.
  final ideasHere = [
    for (final id in unplanned)
      if (stop(id) case final s?)
        if (plannedStops.isEmpty ||
            plannedStops.any((p) => legKm(p, s) <= routeOriginMaxKm))
          id,
  ];
  List<RouteStop> stopsOf(int d) => [
        for (final id in days[d])
          if (stop(id) case final s?) s,
      ];
  double walkKm(List<RouteStop> route) {
    var total = 0.0;
    for (var i = 1; i < route.length; i++) {
      total += legKm(route[i - 1], route[i]);
    }
    return total;
  }

  /// The other day with the fewest stops (ties: the nearest day).
  int? lightestOther(int d) {
    int? best;
    for (var o = 0; o < days.length; o++) {
      if (o == d) continue;
      if (best == null ||
          days[o].length < days[best].length ||
          (days[o].length == days[best].length &&
              (o - d).abs() < (best - d).abs())) {
        best = o;
      }
    }
    return best;
  }

  /// [plan] with [id] added to [d] and the day reordered as a short walk.
  TripPlan addTo(TripPlan from, String id, int d) {
    final moved = from.moveToDay(id, d);
    final route = [
      for (final i in moved.days[d])
        if (stop(i) case final s?) s,
    ];
    if (route.length != moved.days[d].length) return moved;
    return moved.withDay(d, [for (final s in orderDayRoute(route)) s.id]);
  }

  // Closed on its day.
  for (var d = 0; d < days.length && d < dates.length; d++) {
    for (final id in days[d]) {
      final hours = places[id]?.openingHours;
      if (!isClosedOn(hours, dates[d].weekday)) continue;
      int? target;
      for (var o = 0; o < days.length && o < dates.length; o++) {
        if (o == d || isClosedOn(hours, dates[o].weekday)) continue;
        if (target == null || days[o].length < days[target].length) target = o;
      }
      if (target == null) continue;
      tips.add(PlanTip(
        kind: PlanTipKind.closed,
        day: d,
        placeId: id,
        otherDay: target,
        fix: addTo(plan, id, target),
      ));
    }
  }

  // Too full: too many stops or too much walking.
  for (var d = 0; d < days.length; d++) {
    final route = stopsOf(d);
    final km = walkKm(route);
    if (days[d].length <= prefs.pace.maxPerDay && km <= prefs.pace.maxWalkKm) {
      continue;
    }
    final target = lightestOther(d);
    if (target == null || days[target].length >= days[d].length - 1) continue;
    // The stop that saves the most walking when it goes.
    String? best;
    var bestSaved = -1.0;
    for (final s in route) {
      final without = [
        for (final r in route)
          if (r.id != s.id) r
      ];
      final saved = km - walkKm(without);
      if (saved > bestSaved) {
        bestSaved = saved;
        best = s.id;
      }
    }
    if (best == null) continue;
    tips.add(PlanTip(
      kind: PlanTipKind.full,
      day: d,
      placeId: best,
      otherDay: target,
      count: days[d].length,
      km: km,
      fix: addTo(plan, best, target),
    ));
  }

  // Unbalanced, quiet days.
  final fullest = days.isEmpty
      ? null
      : List.generate(days.length, (i) => i)
          .reduce((a, b) => days[b].length > days[a].length ? b : a);
  for (var d = 0; d < days.length; d++) {
    if (days[d].length > 1) continue;
    final here = stopsOf(d);
    // Close to the day's stop, or anywhere when the day is empty.
    double near(String id) {
      final s = stop(id);
      if (s == null) return double.infinity;
      return here.isEmpty ? 0 : legKm(here.first, s);
    }

    if (fullest != null &&
        fullest != d &&
        days[fullest].length >= days[d].length + 3) {
      final pick = [...days[fullest]]
        ..sort((a, b) => near(a).compareTo(near(b)));
      tips.add(PlanTip(
        kind: PlanTipKind.unbalanced,
        day: d,
        placeId: pick.first,
        otherDay: fullest,
        count: days[d].length,
        otherCount: days[fullest].length,
        fix: addTo(plan, pick.first, d),
      ));
      continue;
    }
    final ideas = [
      for (final id in ideasHere)
        if (here.isEmpty || near(id) <= quietSuggestKm) id
    ]..sort((a, b) => near(a).compareTo(near(b)));
    if (ideas.isNotEmpty) {
      final s = stop(ideas.first)!;
      tips.add(PlanTip(
        kind: PlanTipKind.quiet,
        day: d,
        placeId: ideas.first,
        count: days[d].length,
        minutes: here.isEmpty ? 0 : walkingMinutes(legKm(here.first, s)),
        fix: addTo(plan, ideas.first, d),
      ));
    } else if (days[d].length == 1) {
      tips.add(PlanTip(kind: PlanTipKind.quietSearch, day: d, count: 1));
    }
  }

  // A long walk a better order shortens.
  for (var d = 0; d < days.length; d++) {
    final route = stopsOf(d);
    if (route.length < 3 || route.length != days[d].length) continue;
    var longest = -1;
    var longestKm = 0.0;
    for (var i = 1; i < route.length; i++) {
      final km = legKm(route[i - 1], route[i]);
      if (km > longestKm) {
        longestKm = km;
        longest = i;
      }
    }
    if (longestKm < longWalkKm) continue;
    final better = orderDayRoute(route);
    if (walkKm(better) > walkKm(route) * 0.85) continue;
    tips.add(PlanTip(
      kind: PlanTipKind.longWalk,
      day: d,
      placeId: route[longest - 1].id,
      otherPlaceId: route[longest].id,
      minutes: walkingMinutes(longestKm),
      fix: plan.withDay(d, [for (final s in better) s.id]),
    ));
  }

  // Ideas on no day, while some day has room.
  final waiting = ideasHere;
  final open = [
    for (var d = 0; d < days.length; d++)
      if (days[d].length < prefs.pace.maxPerDay) d
  ];
  if (waiting.isNotEmpty && open.isNotEmpty) {
    var fixed = plan;
    for (final id in waiting) {
      // The day with room whose stops are closest.
      int? best;
      var bestKm = double.infinity;
      for (final d in open) {
        if (fixed.days[d].length >= prefs.pace.maxPerDay) continue;
        final km = [
          for (final i in fixed.days[d])
            if (stop(i) case final s?) legKm(s, stop(id)!)
        ].fold(double.infinity, (a, b) => a < b ? a : b);
        final score = km.isFinite ? km : 50.0;
        if (score < bestKm) {
          bestKm = score;
          best = d;
        }
      }
      if (best == null) break;
      fixed = addTo(fixed, id, best);
    }
    if (!identical(fixed, plan)) {
      tips.add(PlanTip(
        kind: PlanTipKind.unplanned,
        day: -1,
        count: waiting.length,
        fix: fixed,
      ));
    }
  }

  tips.sort((a, b) => a.kind.index.compareTo(b.kind.index));
  return tips;
}

const _days = {'Mo': 1, 'Tu': 2, 'We': 3, 'Th': 4, 'Fr': 5, 'Sa': 6, 'Su': 7};

/// Whether OpenStreetMap [hours] say the place is closed all day on
/// [weekday] (1 = Monday). Only sure answers count: rules with months,
/// weeks, holidays only or anything else unusual give false, so a tip never
/// rests on a guess.
@visibleForTesting
bool isClosedOn(String? hours, int weekday) {
  if (hours == null || hours.trim().isEmpty) return false;
  final text = hours.trim();
  if (text == '24/7') return false;
  if (RegExp(r'\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec|week)\b')
          .hasMatch(text) ||
      text.contains('||') ||
      text.contains('"')) {
    return false;
  }
  final open = <int>{};
  final closed = <int>{};
  for (final raw in text.split(';')) {
    final rule = raw.trim();
    if (rule.isEmpty) continue;
    final m = RegExp(
            r'^((?:Mo|Tu|We|Th|Fr|Sa|Su|PH)(?:\s*[-,]\s*(?:Mo|Tu|We|Th|Fr|Sa|Su|PH))*)\s*(.*)$')
        .firstMatch(rule);
    // A rule without days applies every day: open.
    if (m == null) return false;
    final daysPart = m.group(1)!;
    final rest = m.group(2)!.trim();
    final set = _parseDays(daysPart);
    if (set == null) return false;
    if (rest == 'off' || rest == 'closed') {
      closed.addAll(set);
    } else if (RegExp(r'\d').hasMatch(rest)) {
      open.addAll(set);
    } else {
      return false;
    }
  }
  if (open.isEmpty) return false;
  return closed.contains(weekday) || !open.contains(weekday);
}

Set<int>? _parseDays(String spec) {
  final result = <int>{};
  for (final part in spec.split(',')) {
    final p = part.trim();
    if (p == 'PH') continue;
    final range = p.split('-').map((s) => s.trim()).toList();
    final from = _days[range.first];
    final to = _days[range.last];
    if (from == null || to == null || range.length > 2) return null;
    for (var d = from;; d = d % 7 + 1) {
      result.add(d);
      if (d == to) break;
    }
  }
  return result;
}
