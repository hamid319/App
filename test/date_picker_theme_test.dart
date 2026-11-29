import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/core/constants/colors.dart';
import 'package:outwego/l10n/app_localizations.dart';

void main() {
  testWidgets('a date picker from a dark tab page is readable', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DarkTabPage(
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDateRangePicker(
                context: context,
                firstDate: DateTime(2026, 12),
                lastDate: DateTime(2027, 12),
                builder: withAppTheme,
              ),
              child: const Text('dates'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('dates'));
    await tester.pumpAndSettle();

    final picker = find.byType(DateRangePickerDialog);
    final theme = Theme.of(tester.element(picker));
    // Not the dark tab page: the day numbers are ink and need a light page.
    expect(theme.scaffoldBackgroundColor, isNot(AppPalette.tabPage));
    final dayText = theme.colorScheme.onSurface.computeLuminance();
    final page = theme.scaffoldBackgroundColor.computeLuminance();
    expect((page - dayText).abs(), greaterThan(0.5));
  });
}
