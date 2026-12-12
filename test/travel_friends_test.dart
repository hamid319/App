import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/travel_presence.dart';
import 'package:outwego/common/utils/travel_friends.dart';

const _athens = GroupLocation(
    countryCode: 'GR',
    countryName: 'Greece',
    cityId: 'athens',
    cityName: 'Athens',
    lat: 37.98,
    lng: 23.73);

GroupModel _trip(String id, List<String> members,
        {DateTime? start, DateTime? end, GroupLocation? location}) =>
    GroupModel(
        groupId: id,
        members: members,
        tripStart: start,
        tripEnd: end,
        location: location);

void main() {
  final today = DateTime(2026, 12, 12);

  test('travel friends: everyone from shared trips, minus me and blocked', () {
    final trips = [
      _trip('past', ['me', 'lea', 'tom']),
      _trip('now', ['me', 'lea', 'ana']),
    ];
    expect(travelFriendUids(trips, 'me', {'tom'}), ['ana', 'lea']);
    expect(
        travelFriendUids(
            [
              _trip('solo', ['me'])
            ],
            'me',
            {}),
        isEmpty);
  });

  test('my status: the ongoing trip destination until its last day', () {
    final trips = [
      _trip('later', ['me'], start: DateTime(2027, 1, 1), location: _athens),
      _trip('now', ['me'],
          start: DateTime(2026, 12, 10),
          end: DateTime(2026, 12, 20, 18),
          location: _athens),
    ];
    final p = presenceOnTrip(trips, 'me', today)!;
    expect(p.location.cityId, 'athens');
    expect(p.until, DateTime(2026, 12, 20));
    expect(presenceOnTrip([trips.first], 'me', today), isNull);
    expect(
        presenceOnTrip([
          _trip('x', ['me'], start: DateTime(2026, 12, 10))
        ], 'me', today),
        isNull,
        reason: 'no destination, nothing to show');
  });

  test('friends travelling: only running statuses of current friends', () {
    TravelPresence s(String uid, DateTime until) =>
        TravelPresence(uid: uid, location: _athens, until: until);
    final shown = friendsTravelling([
      s('lea', DateTime(2026, 12, 14)),
      s('ana', DateTime(2026, 12, 20)),
      s('old', DateTime(2026, 12, 11)),
      s('gone', DateTime(2026, 12, 30)),
    ], {
      'lea',
      'ana',
      'old'
    }, today);
    expect(shown.map((p) => p.uid), ['ana', 'lea']);
  });

  test('status survives a JSON round trip, signature follows the data', () {
    final p = TravelPresence(
        uid: 'me', location: _athens, until: DateTime(2026, 12, 20));
    final json = p.toJson(visibleTo: ['lea']);
    final back = TravelPresence.fromJson('me', json);
    expect(back.location.cityName, 'Athens');
    expect(back.until, DateTime(2026, 12, 20));
    expect(json['visibleTo'], ['lea']);
    expect(p.signature(['lea']), isNot(p.signature(['lea', 'ana'])));
  });
}
