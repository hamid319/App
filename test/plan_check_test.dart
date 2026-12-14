import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/models/place_model.dart';
import 'package:outwego/common/models/trip_plan.dart';
import 'package:outwego/common/models/trip_plan_prefs.dart';
import 'package:outwego/common/utils/day_route.dart';
import 'package:outwego/common/utils/plan_check.dart';
import 'package:outwego/common/utils/trip_days.dart';

/// About 111 m per 0.001 degree of latitude.
PlaceModel _p(String id, double lat, double lng,
        {String? hours, List<String> types = const []}) =>
    PlaceModel(
        id: id,
        name: id,
        lat: lat,
        lng: lng,
        openingHours: hours,
        types: types);

Map<String, PlaceModel> _byId(List<PlaceModel> places) =>
    {for (final p in places) p.id: p};

void main() {
  group('opening hours', () {
    test('days that are not listed are closed', () {
      expect(isClosedOn('Tu-Su 10:00-18:00', DateTime.monday), isTrue);
      expect(isClosedOn('Tu-Su 10:00-18:00', DateTime.sunday), isFalse);
      expect(isClosedOn('Mo-Fr 09:00-17:00; Sa 10:00-14:00', DateTime.sunday),
          isTrue);
    });

    test('an explicit off day is closed', () {
      expect(
          isClosedOn('Mo-Su 10:00-18:00; We off', DateTime.wednesday), isTrue);
    });

    test('ranges over the week end wrap around', () {
      expect(isClosedOn('Fr-Mo 11:00-23:00', DateTime.sunday), isFalse);
      expect(isClosedOn('Fr-Mo 11:00-23:00', DateTime.wednesday), isTrue);
    });

    test('anything unsure counts as open', () {
      for (final hours in [
        null,
        '',
        '24/7',
        '10:00-18:00',
        'Apr-Oct Mo-Su 09:00-19:00',
        'Mo-Fr 09:00-17:00 || "by appointment"',
        'sunrise-sunset',
      ]) {
        expect(isClosedOn(hours, DateTime.monday), isFalse, reason: hours);
      }
    });
  });

  group('plan check', () {
    test('a closed stop moves to a day it is open', () {
      final places = _byId([
        _p('museum', 52.0, 4.0, hours: 'Tu-Su 10:00-18:00'),
        _p('park', 52.001, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['museum', 'park'],
        ['park2'],
      ]);
      final tips = checkPlan(
        plan: plan,
        places: places,
        // A Monday and a Tuesday.
        dates: [DateTime(2027, 1, 4), DateTime(2027, 1, 5)],
      );
      final closed = tips.firstWhere((t) => t.kind == PlanTipKind.closed);
      expect(closed.placeId, 'museum');
      expect(closed.otherDay, 1);
      expect(closed.fix!.days[1], contains('museum'));
      expect(closed.fix!.days[0], isNot(contains('museum')));
    });

    test('a day over the pace gives one stop to the lightest day', () {
      final places = _byId([
        for (var i = 0; i < 5; i++) _p('a$i', 52.0 + i * 0.002, 4.0),
        _p('b0', 52.0, 4.01),
      ]);
      final plan = TripPlan(
        days: [
          ['a0', 'a1', 'a2', 'a3', 'a4'],
          ['b0'],
        ],
        prefs: const TripPlanPrefs(pace: PlanPace.relaxed),
      );
      final tip = checkPlan(plan: plan, places: places)
          .firstWhere((t) => t.kind == PlanTipKind.full);
      expect(tip.day, 0);
      expect(tip.otherDay, 1);
      expect(tip.fix!.days[0], hasLength(4));
      expect(tip.fix!.days[1], hasLength(2));
      // The plan keeps the group's answers.
      expect(tip.fix!.prefs, plan.prefs);
    });

    test('a quiet day next to a full one gets the closest stop', () {
      final places = _byId([
        _p('a0', 52.0, 4.0),
        _p('a1', 52.01, 4.0),
        _p('a2', 52.02, 4.0),
        _p('a3', 52.03, 4.0),
        _p('b0', 52.031, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['a0', 'a1', 'a2', 'a3'],
        ['b0'],
      ]);
      final tip = checkPlan(plan: plan, places: places)
          .firstWhere((t) => t.kind == PlanTipKind.unbalanced);
      expect(tip.day, 1);
      expect(tip.placeId, 'a3');
      expect(tip.fix!.days[1], containsAll(['a3', 'b0']));
    });

    test('a quiet day suggests the nearest wishlist idea', () {
      final places = _byId([
        _p('a0', 52.0, 4.0),
        _p('far', 52.1, 4.0),
        _p('near', 52.001, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['a0'],
      ]);
      final tips =
          checkPlan(plan: plan, places: places, unplanned: ['far', 'near']);
      final quiet = tips.firstWhere((t) => t.kind == PlanTipKind.quiet);
      expect(quiet.placeId, 'near');
      expect(quiet.fix!.days[0], containsAll(['a0', 'near']));
    });

    test('ideas far away or in another city are never suggested', () {
      final places = _byId([
        _p('a0', 52.0, 4.0),
        // 5 km away: too far for a quiet day, same city.
        _p('walk', 52.045, 4.0),
        // Athens.
        _p('athens', 37.97, 23.72),
      ]);
      final plan = TripPlan(days: [
        ['a0'],
      ]);
      final tips =
          checkPlan(plan: plan, places: places, unplanned: ['athens', 'walk']);
      expect(tips.where((t) => t.kind == PlanTipKind.quiet), isEmpty);
      final unplanned = tips.firstWhere((t) => t.kind == PlanTipKind.unplanned);
      expect(unplanned.count, 1);
      expect(unplanned.fix!.allPlaceIds, isNot(contains('athens')));
    });

    test('a quiet day without ideas invites to look around', () {
      final plan = TripPlan(days: [
        ['a0'],
      ]);
      final tips = checkPlan(plan: plan, places: _byId([_p('a0', 52.0, 4.0)]));
      expect(tips.single.kind, PlanTipKind.quietSearch);
      expect(tips.single.fix, isNull);
    });

    test('a zigzag day gets a shorter order', () {
      final places = _byId([
        _p('a', 52.0, 4.0),
        _p('b', 52.06, 4.0),
        _p('c', 52.01, 4.0),
        _p('d', 52.07, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['a', 'b', 'c', 'd'],
      ]);
      final tip = checkPlan(plan: plan, places: places)
          .firstWhere((t) => t.kind == PlanTipKind.longWalk);
      expect(tip.fix!.days[0], ['a', 'c', 'b', 'd']);
      expect(tip.minutes, greaterThan(40));
    });

    test('wishlist ideas go to days with room', () {
      final places = _byId([
        _p('a0', 52.0, 4.0),
        _p('a1', 52.001, 4.0),
        _p('b0', 52.05, 4.0),
        _p('b1', 52.051, 4.0),
        _p('new', 52.0505, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['a0', 'a1'],
        ['b0', 'b1'],
      ]);
      final tip = checkPlan(plan: plan, places: places, unplanned: ['new'])
          .firstWhere((t) => t.kind == PlanTipKind.unplanned);
      expect(tip.count, 1);
      expect(tip.fix!.days[1], contains('new'));
    });

    test('a good plan has no tips', () {
      final places = _byId([
        for (var i = 0; i < 3; i++) _p('a$i', 52.0 + i * 0.002, 4.0),
        for (var i = 0; i < 3; i++) _p('b$i', 52.02 + i * 0.002, 4.0),
      ]);
      final plan = TripPlan(days: [
        ['a0', 'a1', 'a2'],
        ['b0', 'b1', 'b2'],
      ]);
      expect(checkPlan(plan: plan, places: places), isEmpty);
    });
  });

  group('building with the assistant answers', () {
    final stops = [
      for (var i = 0; i < 12; i++)
        RouteStop(id: 's$i', lat: 52.0 + i * 0.002, lng: 4.0),
    ];

    test('the pace caps the stops per day', () {
      final days = distributeStopsOverDays(stops, 3, perDay: 3);
      expect(days.map((d) => d.length), [3, 3, 3]);
    });

    test('half edge days take fewer stops', () {
      final days =
          distributeStopsOverDays(stops, 3, perDay: 4, halfEdgeDays: true);
      expect(days.map((d) => d.length), [2, 4, 2]);
    });

    test('without half days it spreads evenly as before', () {
      final days = distributeStopsOverDays(stops.take(7).toList(), 3);
      expect(days.map((d) => d.length), [3, 2, 2]);
    });

    test('lunch goes in the middle of each day, nearest first', () {
      final byId = {
        for (final s in stops) s.id: s,
        'cafe': const RouteStop(id: 'cafe', lat: 52.003, lng: 4.0),
        'far': const RouteStop(id: 'far', lat: 53.0, lng: 4.0),
      };
      final days = addLunchStops(
        [
          ['s0', 's1', 's2', 's3'],
          <String>[],
        ],
        byId,
        [byId['far']!, byId['cafe']!],
      );
      expect(days[0], ['s0', 's1', 'cafe', 's2', 's3']);
      expect(days[1], isEmpty);
    });
  });

  test('assistant answers survive a round trip and unknown values', () {
    const prefs = TripPlanPrefs(
        pace: PlanPace.packed,
        start: PlanStart.late,
        halfEdgeDays: true,
        lunch: true);
    expect(TripPlanPrefs.fromJson(prefs.toJson()), prefs);
    expect(
        TripPlanPrefs.fromJson({'pace': 'marathon'}).pace, PlanPace.balanced);
  });
}
