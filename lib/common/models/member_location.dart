import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:meta/meta.dart';

import '../utils/trip_days.dart';
import 'group_model.dart';

/// Where a trip member is right now, while they share it with the trip
/// (`groups/{groupId}/locations/{uid}`): the last point only, no history.
@immutable
class MemberLocation {
  const MemberLocation({
    required this.uid,
    required this.lat,
    required this.lng,
    required this.updatedAt,
  });

  final String uid;
  final double lat;
  final double lng;
  final DateTime updatedAt;

  /// Older points are left off the map: the member stopped sharing or has
  /// not opened the app for a long time.
  static const maxAge = Duration(hours: 12);

  factory MemberLocation.fromJson(String uid, Map<String, dynamic> json) {
    final at = json['updatedAt'];
    return MemberLocation(
      uid: uid,
      lat: (json['lat'] as num?)?.toDouble() ?? 0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0,
      // A pending server timestamp (own write, not confirmed yet) is now.
      updatedAt: at is Timestamp ? at.toDate() : DateTime.now(),
    );
  }
}

/// The other members' points worth showing at [now]: still in the trip,
/// not [me], fresher than [MemberLocation.maxAge]; most recent first.
List<MemberLocation> visibleMemberLocations(
  List<MemberLocation> all,
  List<String> members,
  String me,
  DateTime now,
) {
  return all
      .where((l) =>
          l.uid != me &&
          members.contains(l.uid) &&
          now.difference(l.updatedAt) < MemberLocation.maxAge)
      .toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
}

/// Of the trips [shared] with their group, those to share on [now] (under
/// way, with company) and those to stop for good (over).
({Set<String> active, Set<String> ended}) locationTrips(
  List<GroupModel> trips,
  Set<String> shared,
  DateTime now,
) {
  final active = <String>{}, ended = <String>{};
  for (final id in shared) {
    final trip = trips.where((t) => t.groupId == id).firstOrNull;
    // Left trips: leaving deleted the point already, and a list still
    // loading must not turn sharing off.
    if (trip == null) continue;
    if (isTripOver(trip.tripStart, trip.tripEnd, now)) {
      ended.add(id);
    } else if (!trip.isSolo && ongoingTrip([trip], now) != null) {
      active.add(id);
    }
  }
  return (active: active, ended: ended);
}
