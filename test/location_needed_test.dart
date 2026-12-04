import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/core/services/location_service.dart';
import 'package:outwego/features/home/logic/home_feed_controller.dart';
import 'package:outwego/features/home/widgets/location_needed.dart';
import 'package:outwego/l10n/app_localizations.dart';
import 'package:outwego/main_providers.dart';

class _NoLocation extends LocationService {
  _NoLocation(this.problem);

  final LocationProblem problem;
  int calls = 0;
  final opened = <LocationProblem>[];

  @override
  Future<Position> getCurrentLocation() async {
    calls++;
    throw LocationUnavailable(problem);
  }

  @override
  Future<void> openSettingsFor(LocationProblem problem) async =>
      opened.add(problem);
}

Future<VoidCallback> _pump(
    WidgetTester tester, _NoLocation service, LocationProblem problem,
    {Locale locale = const Locale('en')}) async {
  var retries = 0;
  void retry() => retries++;
  await tester.pumpWidget(ProviderScope(
    overrides: [locationServiceProvider.overrideWithValue(service)],
    child: MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: LocationNeeded(problem: problem, onRetry: retry)),
    ),
  ));
  return () => expect(retries, greaterThan(0));
}

void main() {
  test('near me fails with the reason instead of a made-up place', () async {
    final service = _NoLocation(LocationProblem.denied);
    final container = ProviderContainer(
      overrides: [locationServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    final sub = container.listen(nearbyPlacesProvider(10), (_, __) {});
    await expectLater(
      container.read(nearbyPlacesProvider(10).future),
      throwsA(isA<LocationUnavailable>()
          .having((e) => e.problem, 'problem', LocationProblem.denied)),
    );
    // Asking again on its own would not help, so it is not retried.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(service.calls, 1);
    sub.close();
  });

  testWidgets('denied: pick a city or allow location', (tester) async {
    final service = _NoLocation(LocationProblem.denied);
    final retried = await _pump(tester, service, LocationProblem.denied);

    expect(find.text('Where are you right now?'), findsOneWidget);
    expect(find.text('Pick a city'), findsOneWidget);
    await tester.tap(find.text('Allow location'));
    retried();
  });

  testWidgets('denied for good opens the app settings', (tester) async {
    final service = _NoLocation(LocationProblem.deniedForever);
    await _pump(tester, service, LocationProblem.deniedForever);

    await tester.tap(find.text('Allow location'));
    expect(service.opened, [LocationProblem.deniedForever]);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('no fix: try again, in German', (tester) async {
    final service = _NoLocation(LocationProblem.noFix);
    final retried = await _pump(tester, service, LocationProblem.noFix,
        locale: const Locale('de'));

    expect(find.text('Wo bist du gerade?'), findsOneWidget);
    expect(find.text('Stadt wählen'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton));
    retried();
  });
}
