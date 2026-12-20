import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/auth/ui/auth_screen.dart';
import 'package:outwego/features/auth/widgets/auth_duck.dart';
import 'package:outwego/l10n/l10n.dart';

class _Guest extends AuthController {
  @override
  Future<UserModel?> build() async =>
      UserModel(uid: 'guest', email: '', isAnonymous: true);
}

Future<void> showForm(WidgetTester tester,
    {double scale = 1, bool register = false, bool dark = false}) async {
  await tester.pumpWidget(ProviderScope(
      overrides: [authControllerProvider.overrideWith(_Guest.new)],
      child: MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
              data: MediaQueryData(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: true),
              child: AuthScreen(register: register)))));
  await tester.pumpAndSettle();
}

void main() {
  for (final dark in [false, true]) {
    for (final register in [false, true]) {
      testWidgets(
          'Auth uses app typography and shapes (dark=$dark, register=$register)',
          (tester) async {
        await showForm(tester, dark: dark, register: register);
        final theme = dark ? AppTheme.dark : AppTheme.light;
        final heading = tester.widget<Text>(find
            .text(register ? 'Dein Abenteuer beginnt.' : 'Willkommen zurück!'));
        expect(heading.style?.fontFamily,
            theme.textTheme.headlineMedium?.fontFamily);
        expect(
            heading.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
        final field = Theme.of(tester.element(find.byType(TextFormField).first))
            .inputDecorationTheme;
        expect(field.enabledBorder, theme.inputDecorationTheme.enabledBorder);
        expect(field.focusedBorder, theme.inputDecorationTheme.focusedBorder);
        for (final type in [ElevatedButton, OutlinedButton]) {
          final material = find
              .descendant(
                  of: find.byType(type).first, matching: find.byType(Material))
              .first;
          final button = tester.widget<Material>(material);
          expect(button.shape, isA<StadiumBorder>());
          final style = type == ElevatedButton
              ? theme.elevatedButtonTheme.style!
              : theme.outlinedButtonTheme.style!;
          expect(tester.getSize(material).height,
              greaterThanOrEqualTo(style.minimumSize!.resolve({})!.height));
          if (type == ElevatedButton) {
            expect(button.textStyle?.fontSize,
                style.textStyle!.resolve({})!.fontSize);
          }
        }
      });
    }
  }

  testWidgets('Only email follows the user between forms', (tester) async {
    await showForm(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'a@example.org');
    await tester.enterText(fields.last, 'example');
    await tester.pumpAndSettle();
    expect(tester.widget<AuthDuck>(find.byType(AuthDuck)).private, isTrue);
    final eye = find.byTooltip('Passwort anzeigen');
    await tester.ensureVisible(eye);
    await tester.tap(eye);
    await tester.pumpAndSettle();
    expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isFalse);
    for (final label in [
      'Noch kein Konto? Registrieren',
      'Schon dabei? Anmelden'
    ]) {
      final link = find.text(label);
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('a@example.org'), findsOneWidget);
      expect(
          tester
              .widget<EditableText>(find.byType(EditableText).last)
              .controller
              .text,
          isEmpty);
    }
  });
  for (final register in [true, false]) {
    testWidgets('Narrow screen with large text, register=$register',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await showForm(tester, scale: 2, register: register);
      final submit = find.text(register ? 'Konto erstellen' : 'Anmelden');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('Bitte gib dein Passwort ein'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
