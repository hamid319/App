import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/member_location.dart';

GroupModel _trip(String id, List<String> members,
        {DateTime? start, DateTime? end}) =>
    GroupModel(groupId: id, members: members, tripStart: start, tripEnd: end);

MemberLocation _at(String uid, DateTime at) =>
    MemberLocation(uid: uid, lat: 37.97, lng: 23.72, updatedAt: at);

void main() {
  final now = DateTime(2026, 12, 12, 15);

  test('shows other current members, fresh points, newest first', () {
    final all = [
      _at('me', now),
      _at('lea', now.subtract(const Duration(minutes: 20))),
      _at('tom', now.subtract(const Duration(minutes: 2))),
      _at('gone', now), // left the trip
      _at('old', now.subtract(const Duration(hours: 13))),
    ];
    final shown =
        visibleMemberLocations(all, ['me', 'lea', 'tom', 'old'], 'me', now);
    expect(shown.map((l) => l.uid), ['tom', 'lea']);
  });

  test('shares on trips under way with company, ends finished ones', () {
    final day = Duration(days: 1);
    final trips = [
      _trip('now', ['me', 'lea'], start: now.subtract(day), end: now.add(day)),
      _trip('solo', ['me'], start: now.subtract(day), end: now.add(day)),
      _trip('over', ['me', 'lea'],
          start: now.subtract(day * 5), end: now.subtract(day * 2)),
      _trip('later', ['me', 'lea'],
          start: now.add(day * 3), end: now.add(day * 5)),
    ];
    final r =
        locationTrips(trips, {'now', 'solo', 'over', 'later', 'left'}, now);
    expect(r.active, {'now'});
    // A trip missing from the list (left, or still loading) is not ended.
    expect(r.ended, {'over'});
  });
}
