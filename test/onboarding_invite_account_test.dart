import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:outwego/app/account_entry.dart';
import 'package:outwego/app/routes.dart';
import 'package:outwego/app/theme.dart';
import 'package:outwego/common/models/group_model.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/group/logic/group_controller.dart';
import 'package:outwego/features/onboarding/ui/onboarding_screen.dart';
import 'package:outwego/l10n/app_localizations.dart';
import 'package:outwego/main_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the fake join by code ends.
enum _Join { succeeds, fails, throws }

/// Joins without Firestore: success selects trip `g1`, failure leaves the
/// controller in an error state, `throws` fails before the controller's own
/// error handling (as with a profile that has not loaded yet).
class _FakeGroupController extends GroupController {
  _FakeGroupController(this.outcome);

  final _Join outcome;
  final codes = <String>[];

  @override
  Future<GroupModel?> build() async => null;

  @override
  Future<void> joinByInviteCodeOnly(String code) async {
    codes.add(code);
    if (outcome == _Join.throws) throw StateError('Not authenticated');
    // As the network call does: the controller's build has finished first.
    await Future<void>.delayed(const Duration(milliseconds: 10));
    switch (outcome) {
      case _Join.succeeds:
        ref.read(selectedGroupIdProvider.notifier).updateState('g1');
      case _Join.fails:
        state = AsyncError(Exception('no such code'), StackTrace.empty);
      case _Join.throws:
        break;
    }
  }
}

/// The account's profile without Firebase: resolves when [profile] does.
class _FakeAuthController extends AuthController {
  _FakeAuthController(this.profile);

  final Future<UserModel?> profile;

  @override
  Future<UserModel?> build() => profile;

  void setUser(UserModel user) => state = AsyncData(user);
}

typedef _Account = ({String uid, bool isGuest});

class _Harness {
  _Harness(this.container, this.join, this.accounts, this.auth);

  final ProviderContainer container;
  final _FakeGroupController join;
  final StreamController<_Account?> accounts;
  final _FakeAuthController auth;

  /// The guest becomes a real account, as on the login/register page before
  /// it runs [finishAccountEntry].
  Future<void> signIn(WidgetTester tester) async {
    accounts.add((uid: 'u1', isGuest: false));
    auth.setUser(const UserModel(uid: 'u1', email: 'u1@example.com'));
    await tester.pump();
  }

  String? get pendingCode => container.read(pendingInviteCodeProvider);
}

/// The onboarding with placeholder pages for the places it leads to. The
/// sign-in pages have a button that runs [finishAccountEntry] as they do
/// once auth reports a real account. With [preview], `/` is the dev page
/// that pushes the preview onboarding.
Future<_Harness> _pumpApp(
  WidgetTester tester, {
  bool preview = false,
  _Account? account,
  _Join join = _Join.succeeds,
  double textScale = 1,
  Future<UserModel?>? profile,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  Widget page(String name, {bool canFinish = false}) => Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text('page:$name')),
          body: canFinish
              ? TextButton(
                  onPressed: () => finishAccountEntry(context),
                  child: const Text('finish-entry'),
                )
              : null,
        ),
      );

  final router = GoRouter(
    initialLocation: preview ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: TextButton(
            onPressed: () => context.push('/onboarding'),
            child: const Text('dev-page'),
          ),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(preview: preview),
      ),
      for (final path in ['/login', '/register'])
        GoRoute(
          path: path,
          builder: (context, state) => page(path, canFinish: true),
        ),
      GoRoute(
        path: '/trips',
        builder: (context, state) => page('/trips'),
      ),
      GoRoute(
        path: '/trip/:id',
        builder: (context, state) =>
            page('/trip/${state.pathParameters['id']}'),
      ),
    ],
  );
  addTearDown(router.dispose);

  final fakeJoin = _FakeGroupController(join);
  final accounts = StreamController<_Account?>()..add(account);
  addTearDown(accounts.close);
  // By default the profile of [account] is already loaded.
  final fakeAuth = _FakeAuthController(profile ??
      Future.value(account == null
          ? null
          : UserModel(
              uid: account.uid,
              email: '',
              isAnonymous: account.isGuest,
            )));
  final container = ProviderContainer(overrides: [
    routerProvider.overrideWithValue(router),
    currentAccountProvider.overrideWith((ref) => accounts.stream),
    groupControllerProvider.overrideWith(() => fakeJoin),
    authControllerProvider.overrideWith(() => fakeAuth),
  ]);
  addTearDown(container.dispose);

  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light.copyWith(splashFactory: InkRipple.splashFactory),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  ));
  // Keeps the account stream's value loaded, as the running app does.
  container.listen(currentAccountProvider, (_, __) {});
  container.listen(authControllerProvider, (_, __) {});
  await _wait(tester, 100);
  if (preview) await _tap(tester, find.text('dev-page'));
  return _Harness(container, fakeJoin, accounts, fakeAuth);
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
  await _wait(tester, 400);
}

Future<void> _openSheet(WidgetTester tester) =>
    _tap(tester, find.byKey(const Key('onboarding_have_invite')));

Future<void> _enterCode(WidgetTester tester, String code) async {
  await tester.enterText(
      find.byKey(const Key('onboarding_invite_code_field')), code);
  await tester.pump();
}

Future<Map<String, Object?>> _prefs() async {
  final prefs = await SharedPreferences.getInstance();
  return {for (final k in prefs.getKeys()) k: prefs.get(k)};
}

const _guest = (uid: 'guest-1', isGuest: true);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('preview', () {
    testWidgets('opens the sheet, checks the code and saves nothing',
        (tester) async {
      final app = await _pumpApp(tester, preview: true);
      await _openSheet(tester);

      expect(find.byKey(const Key('onboarding_invite_code_field')),
          findsOneWidget);
      expect(find.byType(OnboardingScreen), findsOneWidget,
          reason: 'the first tap must not close the preview');

      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      expect(find.text('Please enter an Invite Code'), findsOneWidget);

      await _enterCode(tester, 'ab1');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      expect(
          find.text('Invite codes have 6 letters or numbers.'), findsOneWidget);

      await _enterCode(tester, 'abc123');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      expect(find.text('Preview: nothing was saved and no trip was joined.'),
          findsOneWidget);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('page:/register'), findsNothing);
      expect(app.pendingCode, isNull);
      expect(app.join.codes, isEmpty);
      expect(await _prefs(), isEmpty);
    });

    testWidgets(
        'uses the preview language, submits from the keyboard and fits '
        'at 2x text', (tester) async {
      final app = await _pumpApp(tester, preview: true, textScale: 2);
      await _tap(tester, find.text('DE'));
      await _openSheet(tester);

      expect(find.text('Ich habe schon ein Konto'), findsOneWidget);
      await _enterCode(tester, 'abc123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await _wait(tester, 400);

      expect(
          find.text('Vorschau: Nichts gespeichert, keiner Reise beigetreten.'),
          findsOneWidget);
      expect(app.pendingCode, isNull);
      expect(await _prefs(), isEmpty);
    });
  });

  group('first run as a guest', () {
    testWidgets('a code opens register, Back returns, entry joins the trip',
        (tester) async {
      final app = await _pumpApp(tester, account: _guest);
      await _openSheet(tester);
      await _enterCode(tester, 'abc123');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));

      expect(find.text('page:/register'), findsOneWidget);
      expect(app.pendingCode, 'ABC123');
      expect(await _prefs(), isEmpty);

      await tester.pageBack();
      await _wait(tester, 1000);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(app.pendingCode, 'ABC123', reason: 'kept for a second try');

      await _openSheet(tester);
      await _enterCode(tester, 'abc123');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      await app.signIn(tester);
      await _tap(tester, find.text('finish-entry'));

      expect(find.text('page:/trip/g1'), findsOneWidget);
      expect(app.join.codes, ['ABC123']);
      expect(app.pendingCode, isNull, reason: 'used at most once');
      expect((await _prefs())['onboarding_shown'], isTrue);
    });

    testWidgets('a failed join opens the trips with a message', (tester) async {
      final app = await _pumpApp(tester, account: _guest, join: _Join.fails);
      await _openSheet(tester);
      await _enterCode(tester, 'zzz999');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      await app.signIn(tester);
      await _tap(tester, find.text('finish-entry'));

      expect(find.text('page:/trips'), findsOneWidget);
      expect(find.text('Could not join the group.'), findsOneWidget);
      expect(app.pendingCode, isNull);
      expect((await _prefs())['onboarding_shown'], isTrue);
    });

    testWidgets('a join that throws still finishes the entry', (tester) async {
      final app = await _pumpApp(tester, account: _guest, join: _Join.throws);
      await _openSheet(tester);
      await _enterCode(tester, 'zzz999');
      await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
      await app.signIn(tester);
      await _tap(tester, find.text('finish-entry'));

      expect(find.text('page:/trips'), findsOneWidget);
      expect(find.text('Please log in and try again.'), findsOneWidget);
      expect((await _prefs())['onboarding_shown'], isTrue);
    });

    testWidgets('sign-in without a code clears a stale code and opens trips',
        (tester) async {
      final app = await _pumpApp(tester, account: _guest);
      app.container.read(pendingInviteCodeProvider.notifier).set('old111');
      await _openSheet(tester);
      await _tap(tester, find.byKey(const Key('onboarding_invite_sign_in')));

      expect(find.text('page:/login'), findsOneWidget);
      expect(app.pendingCode, isNull);

      await _tap(tester, find.text('finish-entry'));
      expect(find.text('page:/trips'), findsOneWidget);
      expect(app.join.codes, isEmpty);
      expect((await _prefs())['onboarding_shown'], isTrue);
    });
  });

  testWidgets('a signed-in account joins straight from the sheet',
      (tester) async {
    final app = await _pumpApp(tester, account: (uid: 'u1', isGuest: false));
    await _openSheet(tester);
    await _enterCode(tester, 'abc123');
    await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));

    expect(find.text('page:/trip/g1'), findsOneWidget);
    expect(app.join.codes, ['ABC123']);
    expect((await _prefs())['onboarding_shown'], isTrue);
  });

  testWidgets(
      'a signed-in account whose profile is still loading joins once it '
      'has loaded', (tester) async {
    final profile = Completer<UserModel?>();
    final app = await _pumpApp(tester,
        account: (uid: 'u1', isGuest: false), profile: profile.future);
    await _openSheet(tester);
    await _enterCode(tester, 'abc123');
    await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));

    expect(app.join.codes, isEmpty, reason: 'waits for the profile');
    expect(app.pendingCode, 'ABC123');
    expect(find.byType(OnboardingScreen), findsOneWidget);

    profile.complete(const UserModel(uid: 'u1', email: 'u1@example.com'));
    await _wait(tester, 400);

    expect(find.text('page:/trip/g1'), findsOneWidget);
    expect(app.join.codes, ['ABC123'], reason: 'joined exactly once');
    expect(app.pendingCode, isNull);
    expect((await _prefs())['onboarding_shown'], isTrue);
  });

  testWidgets('a profile that never loads keeps the code for another try',
      (tester) async {
    final app = await _pumpApp(tester,
        account: (uid: 'u1', isGuest: false),
        profile: Completer<UserModel?>().future);
    await _openSheet(tester);
    await _enterCode(tester, 'abc123');
    await _tap(tester, find.byKey(const Key('onboarding_invite_continue')));
    await _wait(tester, accountReadyTimeout.inMilliseconds + 200);

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Could not join the group.'), findsOneWidget);
    expect(app.join.codes, isEmpty);
    expect(app.pendingCode, 'ABC123');
    expect(await _prefs(), isEmpty);
  });

  test('sign-in pages stay reachable before onboarding is done', () {
    for (final path in ['/login', '/register', '/forgot-password']) {
      expect(resolveOnboardingRedirect(path: path, hasSeenOnboarding: false),
          isNull);
      // A real account arriving mid-entry is not sent anywhere yet, so the
      // join in finishAccountEntry is never interrupted.
      expect(
        resolveAuthRedirect(
          path: path,
          hasSeenOnboarding: false,
          hasSession: true,
          hasAccount: true,
        ),
        isNull,
      );
    }
    expect(resolveOnboardingRedirect(path: '/trips', hasSeenOnboarding: false),
        '/onboarding');
  });
}
