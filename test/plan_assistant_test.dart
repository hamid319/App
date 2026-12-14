import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/trip_plan_prefs.dart';
import 'package:outwego/features/group/widgets/plan_assistant_sheet.dart';
import 'package:outwego/l10n/app_localizations.dart';

Future<TripPlanPrefs? Function()> _open(WidgetTester tester,
    {required int dayCount}) async {
  TripPlanPrefs? result;
  var done = false;
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          result = await showPlanAssistant(context,
              initial: const TripPlanPrefs(), dayCount: dayCount);
          done = true;
        },
        child: const Text('open'),
      ),
    ),
  ));
  return () {
    expect(done, isTrue);
    return result;
  };
}

void main() {
  testWidgets('asks four questions and returns the answers', (tester) async {
    final result = await _open(tester, dayCount: 3);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Frage 1 von 4'), findsOneWidget);
    await tester.tap(find.text('Entspannt'));
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();

    expect(find.text('Wann geht es morgens los?'), findsOneWidget);
    await tester.tap(find.text('Ausschlafen'));
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Halbe Tage'));
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ja'));
    await tester.tap(find.text('Plan erstellen'));
    await tester.pumpAndSettle();

    expect(
      result(),
      const TripPlanPrefs(
          pace: PlanPace.relaxed,
          start: PlanStart.late,
          halfEdgeDays: true,
          lunch: true),
    );
  });

  testWidgets('one-day trips skip the arrival question', (tester) async {
    await _open(tester, dayCount: 1);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Frage 1 von 3'), findsOneWidget);
  });

  testWidgets('the defaults can be taken straight away', (tester) async {
    final result = await _open(tester, dayCount: 3);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mit Vorschlag planen'));
    await tester.pumpAndSettle();
    expect(result(), const TripPlanPrefs());
  });
}
