import '../models/group_model.dart';
import 'day_route.dart';

/// Most days a trip plan covers.
const int maxTripDays = 14;

/// Most stops on one day of the plan.
const int maxStopsPerDay = 6;

/// The calendar days of a trip (both ends inclusive), capped at
/// [maxTripDays]. A trip without dates has one undated day: an empty list.
List<DateTime> tripDays(DateTime? start, DateTime? end) {
  if (start == null) return const [];
  final first = DateTime(start.year, start.month, start.day);
  final lastRaw = end ?? start;
  final last = DateTime(lastRaw.year, lastRaw.month, lastRaw.day);
  final days = <DateTime>[];
  for (var d = first;
      !d.isAfter(last) && days.length < maxTripDays;
      d = DateTime(d.year, d.month, d.day + 1)) {
    days.add(d);
  }
  return days.isEmpty ? [first] : days;
}

/// Number of plan days for a trip; at least one.
int tripDayCount(DateTime? start, DateTime? end) {
  final days = tripDays(start, end).length;
  return days == 0 ? 1 : days;
}

/// Spreads [stopsByPriority] (most liked first) over [dayCount] days.
///
/// At most [perDay] stops a day are used, the most liked ones; with
/// [halfEdgeDays] the first and the last day (arrival and departure) take
/// half as many. They are put into one short walking route that starts at
/// the favourite, and the route is cut into consecutive pieces sized by
/// each day's room, so each day covers one part of the city. Returns place
/// ids per day; days can be empty when there are fewer stops than days.
List<List<String>> distributeStopsOverDays(
  List<RouteStop> stopsByPriority,
  int dayCount, {
  int perDay = maxStopsPerDay,
  bool halfEdgeDays = false,
}) {
  final caps = dayCapacities(dayCount, perDay, halfEdgeDays: halfEdgeDays);
  final seen = <String>{};
  final unique = [
    for (final s in stopsByPriority)
      if (seen.add(s.id)) s,
  ];
  final chosen = unique.take(caps.fold(0, (a, b) => a + b)).toList();
  final route = orderDayRoute(chosen);
  final sizes = _shareOut(route.length, caps);

  final result = <List<String>>[];
  var index = 0;
  for (final size in sizes) {
    result.add([for (final s in route.sublist(index, index + size)) s.id]);
    index += size;
  }
  return result;
}

/// Room for stops on each of [dayCount] days (at least one day).
List<int> dayCapacities(int dayCount, int perDay, {bool halfEdgeDays = false}) {
  final days = dayCount < 1 ? 1 : dayCount;
  final half = (perDay / 2).ceil();
  return [
    for (var d = 0; d < days; d++)
      halfEdgeDays && days >= 2 && (d == 0 || d == days - 1) ? half : perDay,
  ];
}

/// [total] stops cut into pieces in proportion to [caps], never above a
/// day's room; what is left over goes to the earliest days first.
List<int> _shareOut(int total, List<int> caps) {
  final room = caps.fold(0, (a, b) => a + b);
  if (room == 0) return [for (final _ in caps) 0];
  final sizes = [for (final c in caps) total * c ~/ room];
  var left = total - sizes.fold(0, (a, b) => a + b);
  for (var d = 0; left > 0; d = (d + 1) % caps.length) {
    if (sizes[d] < caps[d]) {
      sizes[d]++;
      left--;
    }
  }
  return sizes;
}

/// Adds one food stop to each day that has stops: the one nearest to the
/// middle of the day's route, inserted where midday falls (after half of
/// the day's stops). Each food stop is used once; days beyond the food
/// stops stay as they are.
List<List<String>> addLunchStops(
  List<List<String>> days,
  Map<String, RouteStop> stopsById,
  List<RouteStop> food,
) {
  final left = List.of(food);
  return [
    for (final day in days)
      if (day.isEmpty || left.isEmpty)
        day
      else
        _withLunch(day, stopsById, left),
  ];
}

List<String> _withLunch(
    List<String> day, Map<String, RouteStop> stopsById, List<RouteStop> left) {
  final at = (day.length / 2).ceil();
  final before = stopsById[day[at - 1]];
  final after = at < day.length ? stopsById[day[at]] : null;
  double cost(RouteStop f) =>
      (before == null ? 0 : legKm(before, f)) +
      (after == null ? 0 : legKm(f, after));
  left.sort((a, b) => cost(a).compareTo(cost(b)));
  final lunch = left.removeAt(0);
  return [...day.sublist(0, at), lunch.id, ...day.sublist(at)];
}

/// Start time (minutes after midnight) of every stop of a day: the first at
/// [startMinute], each next one after [stayMinutes] at the previous stop
/// plus the walk there ([walkMinutes][i] leads to stop i + 1).
List<int> stopStartMinutes(
  List<int> walkMinutes, {
  int startMinute = 10 * 60,
  int stayMinutes = 90,
}) {
  final times = [startMinute];
  for (final walk in walkMinutes) {
    times.add(times.last + stayMinutes + walk);
  }
  return times;
}

/// Whole days from [today] until [start] (negative once it has begun).
int daysUntil(DateTime start, DateTime today) {
  final a = DateTime.utc(today.year, today.month, today.day);
  final b = DateTime.utc(start.year, start.month, start.day);
  return b.difference(a).inDays;
}

/// Whether a trip with these dates is over on [today]. Trips without dates
/// are never over.
bool isTripOver(DateTime? start, DateTime? end, DateTime today) {
  final last = end ?? start;
  if (last == null) return false;
  return daysUntil(last, today) < 0;
}

/// Trips split into upcoming (next first; undated after dated, newest
/// first) and past (most recent first).
({List<GroupModel> upcoming, List<GroupModel> past}) splitTrips(
    List<GroupModel> trips, DateTime today) {
  final upcoming = <GroupModel>[];
  final past = <GroupModel>[];
  for (final t in trips) {
    (isTripOver(t.tripStart, t.tripEnd, today) ? past : upcoming).add(t);
  }
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  upcoming.sort((a, b) {
    final sa = a.tripStart, sb = b.tripStart;
    if (sa != null && sb != null) return sa.compareTo(sb);
    if (sa != null) return -1;
    if (sb != null) return 1;
    return (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch);
  });
  past.sort((a, b) => (b.tripStart ?? epoch).compareTo(a.tripStart ?? epoch));
  return (upcoming: upcoming, past: past);
}

/// The trip under way on [today] (begun and not over); the one that began
/// last when several overlap. Undated trips never count.
GroupModel? ongoingTrip(List<GroupModel> trips, DateTime today) {
  GroupModel? best;
  for (final t in trips) {
    final start = t.tripStart;
    if (start == null || daysUntil(start, today) > 0) continue;
    if (isTripOver(start, t.tripEnd, today)) continue;
    if (best == null || start.isAfter(best.tripStart!)) best = t;
  }
  return best;
}
