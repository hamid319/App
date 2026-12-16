import 'dart:convert';

import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:outwego/app/locale_controller.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/features/onboarding/ui/onboarding_screen.dart';
import 'package:outwego/features/onboarding/widgets/onboarding_city_picker.dart';
import 'package:outwego/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _existingPrefs = '{"interests":["food"],"radiusKm":20}';

/// The app's routes that onboarding can leave to, as plain placeholders.
/// With [preview], `/` is a start page that pushes the preview onboarding.
GoRouter _router({bool preview = false}) => GoRouter(
      initialLocation: preview ? '/' : '/onboarding',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/onboarding'),
              child: const Text('start-page'),
            ),
          ),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingScreen(preview: preview),
        ),
        for (final path in ['/discover', '/home', '/trips'])
          GoRoute(
            path: path,
            builder: (context, state) => Scaffold(body: Text('page:$path')),
          ),
      ],
    );

Future<void> _pumpApp(
  WidgetTester tester, {
  bool preview = false,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp.router(
      theme: AppTheme.light.copyWith(splashFactory: InkRipple.splashFactory),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router(preview: preview),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reducedMotion,
        ),
        child: child!,
      ),
    ),
  ));
  await _wait(tester, 100);
}

/// Steps the clock without pumpAndSettle: the welcome scene loops.
Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  // Steps fade in for 250 ms and ignore taps meanwhile.
  await _wait(tester, 400);
}

/// Picks [name] and goes on to the hold step, or with [toHold] false stops
/// on the stamp step.
Future<void> _pickCity(
  WidgetTester tester,
  String query,
  String name, {
  bool toHold = true,
}) async {
  await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
  await tester.enterText(find.byType(TextField), query);
  await _wait(tester, 100);
  // The list is lazy: at large text the city can start below the fold.
  await tester.scrollUntilVisible(
    find.text(name),
    200,
    scrollable: find
        .descendant(
            of: find.byType(ListView), matching: find.byType(Scrollable))
        .first,
  );
  await _tap(tester, find.text(name).first);
  await _tap(tester, find.byKey(const Key('onboarding_city_continue')));
  if (toHold) {
    await _tap(tester, find.byKey(const Key('onboarding_stamp_next')));
  }
}

Future<Map<String, Object?>> _prefs() async {
  final prefs = await SharedPreferences.getInstance();
  return {for (final k in prefs.getKeys()) k: prefs.get(k)};
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('hold commits Lisbon and opens Discover there', (tester) async {
    await _pumpApp(tester);
    await _pickCity(tester, 'lis', 'Lisbon', toHold: false);

    expect(find.text('Lisbon'), findsWidgets);
    expect(find.textContaining('38.7223'), findsOneWidget);
    expect(find.text('Your Lisbon stamp is waiting'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('onboarding_stamp_next')));
    expect(find.text('Ready to explore Lisbon?'), findsOneWidget);

    final hold = find.byKey(const Key('onboarding_hold_button'));
    await tester.ensureVisible(hold);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await _wait(tester, 1000);
    await gesture.up();
    await _wait(tester, 100);
    // The orange fill is covering the screen; the app opens right after.
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byKey(const Key('onboarding_commit_fill')), findsOneWidget);

    await _wait(tester, 600);
    expect(find.text('page:/discover'), findsOneWidget);
    final prefs = await _prefs();
    expect(prefs['onboarding_shown'], isTrue);
    final discover = jsonDecode(prefs['discover_preferences']! as String)
        as Map<String, dynamic>;
    expect(discover['cityId'], 'pt_lisbon');
  });

  testWidgets('a failed save after the hold lets the user try again',
      (tester) async {
    // A stored value of the wrong type makes reading the Discover
    // preferences throw, so saving the city after the hold fails.
    SharedPreferences.setMockInitialValues({'discover_preferences': 1});
    await _pumpApp(tester);
    await _pickCity(tester, 'lis', 'Lisbon');

    final hold = find.byKey(const Key('onboarding_hold_button'));
    await tester.ensureVisible(hold);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await _wait(tester, 1000);
    await gesture.up();
    await _wait(tester, 1000);
    expect(find.text('page:/discover'), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // The page must be usable again: back button and tap link enabled.
    final link = find.byKey(const Key('onboarding_tap_fallback'));
    expect(tester.widget<TextButton>(link).onPressed, isNotNull);
    expect(
      tester.widget<IconButton>(find.byType(IconButton).first).onPressed,
      isNotNull,
    );

    // Storage works again: a second try opens Discover.
    await (await SharedPreferences.getInstance())
        .remove('discover_preferences');
    await _tap(tester, link);
    await _wait(tester, 1600);
    expect(find.text('page:/discover'), findsOneWidget);
  });

  testWidgets('an early release commits nothing; the tap fallback does',
      (tester) async {
    await _pumpApp(tester);
    await _pickCity(tester, 'lis', 'Lisbon');

    final hold = find.byKey(const Key('onboarding_hold_button'));
    await tester.ensureVisible(hold);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await _wait(tester, 400);
    await gesture.up();
    await _wait(tester, 1500);
    expect(find.text('page:/discover'), findsNothing);
    expect(hold, findsOneWidget);
    expect(await _prefs(), isEmpty);

    await _tap(tester, find.byKey(const Key('onboarding_tap_fallback')));
    await _wait(tester, 1600);
    expect(find.text('page:/discover'), findsOneWidget);
    expect((await _prefs())['onboarding_shown'], isTrue);
  });

  testWidgets('skipping the city keeps the Discover preferences',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'discover_preferences': _existingPrefs});
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
    await _tap(tester, find.byKey(const Key('onboarding_skip_city')));
    await _tap(tester, find.byKey(const Key('onboarding_stamp_next')));
    await _tap(tester, find.byKey(const Key('onboarding_tap_fallback')));
    await _wait(tester, 1600);

    expect(find.text('page:/home'), findsOneWidget);
    final prefs = await _prefs();
    expect(prefs['discover_preferences'], _existingPrefs);
    expect(prefs['onboarding_shown'], isTrue);
  });

  testWidgets('"Not sure yet" keeps the Discover preferences', (tester) async {
    SharedPreferences.setMockInitialValues(
        {'discover_preferences': _existingPrefs});
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
    await _tap(tester, find.text('Not sure yet'));
    await _tap(tester, find.byKey(const Key('onboarding_city_continue')));
    await _tap(tester, find.byKey(const Key('onboarding_stamp_next')));
    await _tap(tester, find.byKey(const Key('onboarding_tap_fallback')));
    await _wait(tester, 1600);

    expect(find.text('page:/home'), findsOneWidget);
    expect((await _prefs())['discover_preferences'], _existingPrefs);
  });

  testWidgets('guest keeps the Discover preferences and opens the feed',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'discover_preferences': _existingPrefs});
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_guest')));

    expect(find.text('page:/home'), findsOneWidget);
    final prefs = await _prefs();
    expect(prefs['discover_preferences'], _existingPrefs);
    expect(prefs['onboarding_shown'], isTrue);
  });

  testWidgets('preview goes back and saves nothing', (tester) async {
    await _pumpApp(tester, preview: true);
    await _tap(tester, find.text('start-page'));
    await _pickCity(tester, 'lis', 'Lisbon');
    await _tap(tester, find.byKey(const Key('onboarding_tap_fallback')));
    await _wait(tester, 1600);

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('start-page'), findsOneWidget);
    expect(await _prefs(), isEmpty);
  });

  testWidgets('German at 2x text with reduced motion fits and opens Discover',
      (tester) async {
    await _pumpApp(
      tester,
      locale: const Locale('de'),
      textScale: 2,
      reducedMotion: true,
    );
    await _pickCity(tester, 'liss', 'Lissabon');
    await _tap(tester, find.byKey(const Key('onboarding_tap_fallback')));
    await _wait(tester, 300);
    expect(find.text('page:/discover'), findsOneWidget);
  });

  testWidgets('a city can be chosen through its semantics action',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
    await tester.enterText(find.byType(TextField), 'lis');
    await _wait(tester, 100);

    final continueButton = find.byKey(const Key('onboarding_city_continue'));
    expect(tester.widget<ElevatedButton>(continueButton).onPressed, isNull);

    final lisbon = find.semantics.byLabel(RegExp(r'^Lisbon'));
    tester.semantics.tap(lisbon);
    await _wait(tester, 300);

    expect(tester.widget<ElevatedButton>(continueButton).onPressed, isNotNull);
    expect(
      lisbon.evaluate().single.getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
  });

  testWidgets('a drag that starts on the hold button cancels the hold',
      (tester) async {
    await _pumpApp(tester);
    await _pickCity(tester, 'lis', 'Lisbon');

    final hold = find.byKey(const Key('onboarding_hold_button'));
    await tester.ensureVisible(hold);
    await tester.pump();
    final gesture = await tester.startGesture(tester.getCenter(hold));
    await _wait(tester, 200);
    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _wait(tester, 1000);
    await gesture.up();
    await _wait(tester, 300);

    expect(find.byKey(const Key('onboarding_stamp_celebration')), findsNothing);
    expect(await _prefs(), isEmpty);
  });

  testWidgets('the language chip in preview saves nothing', (tester) async {
    await _pumpApp(tester, preview: true);
    await _tap(tester, find.text('start-page'));
    await _tap(tester, find.text('DE'));

    expect(find.text("Los geht's"), findsOneWidget);
    expect(await _prefs(), isEmpty);

    await _tap(tester, find.byKey(const Key('onboarding_guest')));
    expect(find.text('start-page'), findsOneWidget);
    final container =
        ProviderScope.containerOf(tester.element(find.text('start-page')));
    expect(container.read(localeControllerProvider), isNull);
    expect(await _prefs(), isEmpty);
  });

  test('city search ignores accents and accepts ae/oe/ue', () {
    for (final query in ['munchen', 'muenchen', 'münchen']) {
      expect(cityNameMatches('München', foldCityQuery(query)), isTrue,
          reason: query);
    }
    expect(cityNameMatches('Köln', foldCityQuery('Koln')), isTrue);
    expect(cityNameMatches('Zürich', foldCityQuery('zurich')), isTrue);
    expect(cityNameMatches('Berlin', foldCityQuery('Koln')), isFalse);
  });

  testWidgets('"Munchen" finds Munich', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
    await tester.enterText(find.byType(TextField), 'Munchen');
    await _wait(tester, 300);
    expect(find.text('Munich'), findsOneWidget);
  });

  testWidgets('a quick second tap on "Let\'s go" picks no city',
      (tester) async {
    await _pumpApp(tester);
    final letsGo = find.byKey(const Key('onboarding_lets_go'));
    final at = tester.getCenter(letsGo);
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(at);
    await _wait(tester, 400);

    final next = tester.widget<ElevatedButton>(
        find.byKey(const Key('onboarding_city_continue')));
    expect(next.onPressed, isNull);
  });

  testWidgets('a drag from the left edge walks one step back', (tester) async {
    await _pumpApp(tester);
    await _pickCity(tester, 'lis', 'Lisbon');
    expect(find.byKey(const Key('onboarding_hold_button')), findsOneWidget);

    await tester.dragFrom(const Offset(5, 600), const Offset(200, 0));
    await _wait(tester, 400);
    expect(find.byKey(const Key('onboarding_stamp_next')), findsOneWidget);

    await tester.dragFrom(const Offset(5, 600), const Offset(200, 0));
    await _wait(tester, 400);
    expect(find.byKey(const Key('onboarding_city_continue')), findsOneWidget);

    await tester.dragFrom(const Offset(5, 600), const Offset(200, 0));
    await _wait(tester, 400);
    expect(find.byKey(const Key('onboarding_lets_go')), findsOneWidget);
  });

  testWidgets('without a city the stamp text names no place', (tester) async {
    await _pumpApp(tester);
    await _tap(tester, find.byKey(const Key('onboarding_lets_go')));
    await _tap(tester, find.byKey(const Key('onboarding_skip_city')));
    expect(find.text('Your first stamp is waiting'), findsOneWidget);
    expect(find.textContaining('every city you visit'), findsOneWidget);
  });
}
