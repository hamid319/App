import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/core/services/walking_route_service.dart';

void main() {
  test('the cache key rounds to about a metre and keeps the order', () {
    final key = WalkingRouteService.routeKey(const [
      (lng: 4.8912345678, lat: 52.3731234),
      (lng: 4.885, lat: 52.36),
    ]);
    expect(key, '4.89123,52.37312;4.88500,52.36000');
  });

  test('reads the line of the first route', () {
    final line = WalkingRouteService.parseRoute('''
      {"code": "Ok", "routes": [{"geometry": {"type": "LineString",
        "coordinates": [[4.89, 52.37], [4.888, 52.368], [4.885, 52.36]]}}]}
    ''');
    expect(line, hasLength(3));
    expect(line!.last, (lng: 4.885, lat: 52.36));
  });

  test('no route, an error or a single point give null', () {
    expect(WalkingRouteService.parseRoute('{"code": "NoRoute", "routes": []}'),
        isNull);
    expect(
        WalkingRouteService.parseRoute(
            '{"code": "InvalidInput", "message": "x"}'),
        isNull);
    expect(
        WalkingRouteService.parseRoute('{"code": "Ok", "routes": [{"geometry": '
            '{"coordinates": [[4.89, 52.37]]}}]}'),
        isNull);
  });

  test('asks nothing for fewer than 2 or more than 25 stops', () async {
    var asked = false;
    final service = WalkingRouteService(token: () async {
      asked = true;
      return 'pk.test';
    });
    expect(await service.route(const [(lng: 1, lat: 1)]), isNull);
    expect(
        await service
            .route([for (var i = 0; i < 26; i++) (lng: 1.0, lat: i * 0.01)]),
        isNull);
    expect(asked, isFalse);
  });
}
