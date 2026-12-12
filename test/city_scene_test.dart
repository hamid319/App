import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/common/widgets/city_scene.dart';
import 'package:outwego/core/constants/popular_cities.dart';

void main() {
  test('the sky follows the local time in the city', () {
    // 12:00 UTC in winter: noon in London, 21:00 in Tokyo.
    final winter = DateTime.utc(2026, 1, 15, 12);
    expect(CityScene.localTime('gb_london', winter), SceneTime.day);
    expect(CityScene.localTime('jp_tokyo', winter), SceneTime.night);
    // 17:00 UTC: 18:00 in Paris in winter, 19:00 in summer (CEST).
    expect(CityScene.localTime('fr_paris', DateTime.utc(2026, 1, 15, 17)),
        SceneTime.sunset);
    expect(CityScene.localTime('fr_paris', DateTime.utc(2026, 7, 15, 20)),
        SceneTime.night);
    expect(CityScene.localTime('fr_paris', DateTime.utc(2026, 7, 15, 18)),
        SceneTime.sunset);
  });

  test('every drawn city is a curated city', () {
    for (final id in CityScene.cityIds) {
      expect(PopularCity.byId(id), isNotNull, reason: id);
    }
    expect(CityScene.supports('fr_paris'), isTrue);
    expect(CityScene.supports('xx_nowhere'), isFalse);
  });

  testWidgets('every city paints, animated and still', (tester) async {
    for (final id in CityScene.cityIds) {
      for (final time in SceneTime.values) {
        await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            SizedBox(
                width: 360,
                height: 232,
                child: CityScene(cityId: id, time: time)),
            SizedBox.square(
                dimension: 56,
                child: CityScene(cityId: id, time: time, animate: false)),
          ]),
        ));
        await tester.pump(const Duration(seconds: 3));
        expect(tester.takeException(), isNull);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
