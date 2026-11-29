import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outwego/app/routes.dart';
import 'package:outwego/core/services/auth_service.dart';
import 'package:outwego/core/services/firestore_service.dart';
import 'package:outwego/core/services/social_sign_in_service.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/features/profile/data/profile_repository.dart';
import 'package:outwego/main_providers.dart';

class _FakeUser implements User {
  _FakeUser(
      {required this.uid,
      required this.isAnonymous,
      this.email,
      this.displayName});

  @override
  final String uid;
  @override
  final bool isAnonymous;
  @override
  final String? email;
  @override
  final String? displayName;

  @override
  Future<void> reload() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserCredential implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSocialSignIn extends SocialSignInService {
  SocialCredential? result;

  @override
  Future<SocialCredential?> signIn(SocialProvider provider) async => result;

  @override
  Future<void> signOut() async {}
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.anonymousError, User? user}) : _user = user;

  final FirebaseAuthException? anonymousError;
  // ignore: close_sinks
  final _changes = StreamController<User?>.broadcast();
  User? _user;
  int linkCalls = 0;
  int registerCalls = 0;
  int credentialLinkCalls = 0;

  /// Thrown by [linkGuestWithCredential], e.g. credential-already-in-use.
  /// With [linkErrorOnce] only the first call throws.
  FirebaseAuthException? linkCredentialError;
  bool linkErrorOnce = false;

  /// Thrown by [signInWithCredential] and [signInWithEmail].
  FirebaseAuthException? credentialSignInError;
  FirebaseAuthException? passwordError;

  /// The email of the Google/Apple account, and the UID Firebase gives it.
  String socialEmail = 'social@b.com';
  String socialUid = 'social-uid';

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    if (credentialSignInError != null) throw credentialSignInError!;
    _user = _FakeUser(uid: socialUid, isAnonymous: false, email: socialEmail);
    return _FakeUserCredential(_user);
  }

  @override
  Future<UserCredential> linkGuestWithCredential(
      AuthCredential credential) async {
    credentialLinkCalls++;
    final error = linkCredentialError;
    if (error != null) {
      if (linkErrorOnce) linkCredentialError = null;
      throw error;
    }
    _user = _FakeUser(
        uid: _user!.uid,
        isAnonymous: false,
        email: _user!.email ?? socialEmail);
    return _FakeUserCredential(_user);
  }

  @override
  Future<void> reauthenticateWithCredential(AuthCredential credential) async {}

  @override
  Future<void> revokeAppleToken(String authorizationCode) async {}

  @override
  User? get currentUser => _user;

  @override
  Stream<User?> authStateChanges() => _changes.stream;

  @override
  Stream<User?> userChanges() => _changes.stream;

  @override
  Future<User?> signInAnonymously() async {
    if (anonymousError != null) throw anonymousError!;
    _user = _FakeUser(uid: 'guest-uid', isAnonymous: true);
    return _user;
  }

  @override
  Future<User?> linkGuestWithEmail(String email, String password) async {
    linkCalls++;
    _user = _FakeUser(uid: _user!.uid, isAnonymous: false, email: email);
    return _user;
  }

  @override
  Future<User?> registerWithEmail(String email, String password) async {
    registerCalls++;
    _user = _FakeUser(uid: 'new-uid', isAnonymous: false, email: email);
    return _user;
  }

  @override
  Future<User?> signInWithEmail(String email, String password) async {
    if (passwordError != null) throw passwordError!;
    _user = _FakeUser(uid: 'existing-uid', isAnonymous: false, email: email);
    return _user;
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    final u = _user!;
    _user = _FakeUser(
        uid: u.uid,
        isAnonymous: u.isAnonymous,
        email: u.email,
        displayName: displayName);
  }

  @override
  Future<void> sendPasswordResetEmail(String email,
      {String? languageCode}) async {}

  @override
  Future<void> reauthenticateWithPassword(String password) async {}

  @override
  Future<void> deleteCurrentUser() async => _user = null;

  @override
  Future<void> signOut() async => _user = null;
}

/// Routes the profile repository's calls to an in-memory Firestore so the
/// real merge/arrayUnion semantics are exercised.
class _FakeFirestoreService implements FirestoreService {
  _FakeFirestoreService(this.db);
  final FakeFirebaseFirestore db;

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
          String collection, String docId) =>
      db.collection(collection).doc(docId).get();

  @override
  Future<void> setDocument(
          String collection, String docId, Map<String, dynamic> data,
          {bool merge = false}) =>
      db.collection(collection).doc(docId).set(data, SetOptions(merge: merge));

  @override
  Future<void> updateDocument(
          String collection, String docId, Map<String, dynamic> data) =>
      db.collection(collection).doc(docId).update(data);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('resolveAuthRedirect', () {
    String? redirect(String path,
            {bool session = true, bool account = false}) =>
        resolveAuthRedirect(
          path: path,
          hasSeenOnboarding: true,
          hasSession: session,
          hasAccount: account,
        );

    test('guests swipe without being sent to login', () {
      expect(redirect('/'), '/home');
      expect(redirect('/home'), isNull);
      expect(redirect('/place/abc'), isNull);
    });

    test('guests may open login and register to upgrade', () {
      expect(redirect('/login'), isNull);
      expect(redirect('/register'), isNull);
    });

    test('real accounts are sent away from the auth screens', () {
      expect(redirect('/login', account: true), '/trips');
      expect(redirect('/register', account: true), '/trips');
      expect(redirect('/', account: true), '/trips');
      expect(redirect('/profile', account: true), isNull);
    });

    test('without any session (guest sign-in failed) login is required', () {
      expect(redirect('/home', session: false), '/login');
      expect(redirect('/favorites', session: false), '/login');
      expect(redirect('/login', session: false), isNull);
      expect(redirect('/register', session: false), isNull);
    });

    test('nothing happens before onboarding was seen', () {
      expect(
        resolveAuthRedirect(
          path: '/home',
          hasSeenOnboarding: false,
          hasSession: false,
          hasAccount: false,
        ),
        isNull,
      );
    });
  });

  group('AuthController guest mode', () {
    late FakeFirebaseFirestore db;
    late _FakeSocialSignIn social;

    ProviderContainer makeContainer(_FakeAuthService auth) {
      final container = ProviderContainer(overrides: [
        authServiceProvider.overrideWithValue(auth),
        socialSignInServiceProvider.overrideWithValue(social),
        profileRepositoryProvider.overrideWithValue(
          ProfileRepository(_FakeFirestoreService(db)),
        ),
      ]);
      addTearDown(container.dispose);
      return container;
    }

    setUp(() {
      db = FakeFirebaseFirestore();
      social = _FakeSocialSignIn();
    });

    SocialCredential apple({String? name}) => SocialCredential(
          provider: SocialProvider.apple,
          credential: OAuthProvider('apple.com').credential(idToken: 't'),
          displayName: name,
          email: 'social@b.com',
          appleAuthorizationCode: 'code',
        );

    test('Apple as guest links the account and keeps UID, favorites, name',
        () async {
      final auth = _FakeAuthService();
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      await db.collection('users').doc('guest-uid').update({
        'favorites': FieldValue.arrayUnion(['place-1']),
      });
      social.result = apple(name: 'Alex Kim');

      await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.apple);

      final user = container.read(authControllerProvider).value!;
      expect(auth.credentialLinkCalls, 1);
      expect(user.uid, 'guest-uid');
      expect(user.isAnonymous, isFalse);
      expect(user.favorites, ['place-1']);
      expect(user.displayName, 'Alex Kim');
      final data = (await db.doc('users/guest-uid').get()).data()!;
      expect(data['email'], 'social@b.com');
      expect(data['displayName'], 'Alex Kim');
      expect(
          (await db.doc('publicProfiles/guest-uid').get()).get('displayName'),
          'Alex Kim');
    });

    test('Google without a session creates the profile on first sign-in',
        () async {
      final auth = _FakeAuthService(
          anonymousError: FirebaseAuthException(code: 'operation-not-allowed'));
      final container = makeContainer(auth);
      expect(await container.read(authControllerProvider.future), isNull);
      social.result = SocialCredential(
        provider: SocialProvider.google,
        credential: GoogleAuthProvider.credential(idToken: 't'),
        displayName: 'Gina',
        email: 'social@b.com',
      );

      await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.google);

      final user = container.read(authControllerProvider).value!;
      expect(user.uid, 'social-uid');
      expect(user.displayName, 'Gina');
      final data = (await db.doc('users/social-uid').get()).data()!;
      expect(data['uid'], 'social-uid');
      expect(data['email'], 'social@b.com');
      expect(data['displayName'], 'Gina');
    });

    test('a returning account keeps its profile name and favorites', () async {
      await db.collection('users').doc('social-uid').set({
        'uid': 'social-uid',
        'email': 'social@b.com',
        'displayName': 'Renamed',
        'favorites': ['p9'],
      });
      final auth = _FakeAuthService(
          anonymousError: FirebaseAuthException(code: 'operation-not-allowed'));
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = apple(name: 'Apple Name');

      await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.apple);

      final user = container.read(authControllerProvider).value!;
      expect(user.displayName, 'Renamed');
      expect(user.favorites, ['p9']);
    });

    test('a guest whose Apple ID already has an account signs into it',
        () async {
      final auth = _FakeAuthService()
        ..linkCredentialError =
            FirebaseAuthException(code: 'credential-already-in-use');
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = apple();

      await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.apple);

      final user = container.read(authControllerProvider).value!;
      expect(user.uid, 'social-uid');
      expect(user.isAnonymous, isFalse);
    });

    test('a guest whose Google email has a password account gets a link offer',
        () async {
      final auth = _FakeAuthService()
        ..linkCredentialError =
            FirebaseAuthException(code: 'email-already-in-use');
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = SocialCredential(
        provider: SocialProvider.google,
        credential: GoogleAuthProvider.credential(idToken: 't'),
        email: 'old@b.com',
      );

      final pending = await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.google);

      expect(pending, isNotNull);
      expect(pending!.email, 'old@b.com');
      expect(pending.provider, SocialProvider.google);
      final state = container.read(authControllerProvider);
      expect(state.hasError, isFalse);
      expect(state.value!.isAnonymous, isTrue);
    });

    test('without a session account-exists also offers the link', () async {
      final auth = _FakeAuthService(
          anonymousError: FirebaseAuthException(code: 'operation-not-allowed'))
        ..credentialSignInError = FirebaseAuthException(
            code: 'account-exists-with-different-credential',
            email: 'old@b.com');
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = apple();

      final pending = await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.apple);

      expect(pending!.email, 'old@b.com');
      expect(container.read(authControllerProvider).hasError, isFalse);
    });

    test('the password connects Google to the existing account', () async {
      await db.collection('users').doc('existing-uid').set({
        'uid': 'existing-uid',
        'email': 'old@b.com',
        'favorites': ['p1'],
      });
      final auth = _FakeAuthService()
        ..linkCredentialError =
            FirebaseAuthException(code: 'email-already-in-use')
        ..linkErrorOnce = true;
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = SocialCredential(
        provider: SocialProvider.google,
        credential: GoogleAuthProvider.credential(idToken: 't'),
        displayName: 'Gina',
        email: 'old@b.com',
      );
      final notifier = container.read(authControllerProvider.notifier);
      final pending = await notifier.signInWith(SocialProvider.google);

      await notifier.linkWithPassword(pending!, 'secret1');

      final user = container.read(authControllerProvider).value!;
      expect(auth.credentialLinkCalls, 2);
      expect(user.uid, 'existing-uid');
      expect(user.isAnonymous, isFalse);
      expect(user.favorites, ['p1']);
      expect(user.displayName, 'Gina');
    });

    test('a wrong password rethrows and keeps the guest session', () async {
      final auth = _FakeAuthService()
        ..linkCredentialError =
            FirebaseAuthException(code: 'email-already-in-use');
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      social.result = SocialCredential(
        provider: SocialProvider.google,
        credential: GoogleAuthProvider.credential(idToken: 't'),
        email: 'old@b.com',
      );
      final notifier = container.read(authControllerProvider.notifier);
      final pending = await notifier.signInWith(SocialProvider.google);
      auth.passwordError = FirebaseAuthException(code: 'wrong-password');

      await expectLater(notifier.linkWithPassword(pending!, 'nope'),
          throwsA(isA<FirebaseAuthException>()));

      final state = container.read(authControllerProvider);
      expect(state.hasError, isFalse);
      expect(state.value!.uid, 'guest-uid');
    });

    test('closing the sign-in sheet keeps the guest session, no error',
        () async {
      final container = makeContainer(_FakeAuthService());
      await container.read(authControllerProvider.future);

      await container
          .read(authControllerProvider.notifier)
          .signInWith(SocialProvider.google);

      final state = container.read(authControllerProvider);
      expect(state.hasError, isFalse);
      expect(state.value!.uid, 'guest-uid');
      expect(state.value!.isAnonymous, isTrue);
    });

    test('signs in anonymously and creates the guest profile', () async {
      final container = makeContainer(_FakeAuthService());

      final user = await container.read(authControllerProvider.future);

      expect(user, isNotNull);
      expect(user!.isAnonymous, isTrue);
      final doc = await db.collection('users').doc('guest-uid').get();
      expect(doc.exists, isTrue);
      // The update rule requires uid == userId.
      expect(doc.data()!['uid'], 'guest-uid');
    });

    test('a rename in the profile wins over the sign-up name in Auth',
        () async {
      await db.collection('users').doc('u1').set({
        'uid': 'u1',
        'email': 'a@b.com',
        'displayName': 'Maximilian',
      });
      final container = makeContainer(_FakeAuthService(
        user: _FakeUser(
            uid: 'u1',
            isAnonymous: false,
            email: 'a@b.com',
            displayName: 'Max'),
      ));

      final user = await container.read(authControllerProvider.future);

      expect(user!.displayName, 'Maximilian');
    });

    test('falls back to no session when Anonymous Auth is disabled', () async {
      final container = makeContainer(_FakeAuthService(
        anonymousError: FirebaseAuthException(code: 'operation-not-allowed'),
      ));

      expect(await container.read(authControllerProvider.future), isNull);
    });

    test('sign-up as guest links the account and keeps UID and favorites',
        () async {
      final auth = _FakeAuthService();
      final container = makeContainer(auth);
      await container.read(authControllerProvider.future);
      await db.collection('users').doc('guest-uid').update({
        'favorites': FieldValue.arrayUnion(['place-1']),
      });

      await container
          .read(authControllerProvider.notifier)
          .signup('a@b.com', 'secret1', displayName: 'Alex');

      final user = container.read(authControllerProvider).value!;
      expect(auth.linkCalls, 1);
      expect(auth.registerCalls, 0);
      expect(user.uid, 'guest-uid');
      expect(user.isAnonymous, isFalse);
      expect(user.favorites, ['place-1']);
      final data =
          (await db.collection('users').doc('guest-uid').get()).data()!;
      expect(data['email'], 'a@b.com');
      expect(data['displayName'], 'Alex');
      expect(data['favorites'], ['place-1']);
    });

    test('logging in as guest switches to the existing account', () async {
      final container = makeContainer(_FakeAuthService());
      await container.read(authControllerProvider.future);

      await container
          .read(authControllerProvider.notifier)
          .login('old@b.com', 'secret1');

      final user = container.read(authControllerProvider).value!;
      expect(user.uid, 'existing-uid');
      expect(user.isAnonymous, isFalse);
    });

    test('merging profile fields never wipes favorites', () async {
      final repo = ProfileRepository(_FakeFirestoreService(db));
      await db.collection('users').doc('guest-uid').set({
        'uid': 'guest-uid',
        'email': '',
        'favorites': ['place-1'],
        'groups': <String>[],
      });

      await repo.upsertUserProfile('guest-uid', {'email': ''});

      final data =
          (await db.collection('users').doc('guest-uid').get()).data()!;
      expect(data['favorites'], ['place-1']);
    });

    test('PayPal stays private and legacy public copies are removed', () async {
      final repo = ProfileRepository(_FakeFirestoreService(db));
      await db
          .collection('users')
          .doc('u1')
          .set({'uid': 'u1', 'email': 'a@b.c'});
      await db
          .collection('publicProfiles')
          .doc('u1')
          .set({'paypalHandle': 'old'});

      await repo.updateUserProfile(
          'u1', {'displayName': 'Ana', 'favorites': <String>[]});
      await repo.upsertUserProfile('u1', {'paypalHandle': 'ana', 'email': 'x'});

      final public =
          (await db.collection('publicProfiles').doc('u1').get()).data();
      expect(public, {'displayName': 'Ana'});
      expect((await db.doc('users/u1').get()).get('paypalHandle'), 'ana');
      final read = await repo.getPublicProfile('u1');
      expect(read.displayName, 'Ana');
      expect(read.email, isEmpty);
    });
  });
}
