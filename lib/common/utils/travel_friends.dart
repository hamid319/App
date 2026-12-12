import '../models/group_model.dart';
import '../models/travel_presence.dart';
import 'trip_days.dart';

/// Most friends a status is shared with; keep in sync with firestore.rules
/// (presence/{uid}).
const maxTravelFriends = 500;

/// Everyone who shares a trip with [me], past or present, minus [blocked]:
/// the people who may see where [me] travels, sorted for stable writes.
List<String> travelFriendUids(
  List<GroupModel> trips,
  String me,
  Set<String> blocked,
) {
  final friends = <String>{
    for (final t in trips)
      for (final m in t.members)
        if (m != me && !blocked.contains(m)) m,
  };
  return (friends.toList()..sort()).take(maxTravelFriends).toList();
}

/// The status [me] shares on [today]: the ongoing trip's destination until
/// its last day; null without an ongoing trip that has a destination.
TravelPresence? presenceOnTrip(
    List<GroupModel> trips, String me, DateTime today) {
  final trip = ongoingTrip(trips, today);
  final location = trip?.location;
  if (trip == null || location == null) return null;
  final last = trip.tripEnd ?? trip.tripStart!;
  return TravelPresence(
    uid: me,
    location: location,
    until: DateTime(last.year, last.month, last.day),
  );
}

/// Statuses worth showing on [today]: still running, from current friends
/// (a link ends when the shared trip is gone), latest end first.
List<TravelPresence> friendsTravelling(
  List<TravelPresence> statuses,
  Set<String> friends,
  DateTime today,
) {
  return statuses
      .where((p) => friends.contains(p.uid) && daysUntil(p.until, today) >= 0)
      .toList()
    ..sort((a, b) => b.until.compareTo(a.until));
}
