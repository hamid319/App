import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:outwego/common/models/user_model.dart';
import 'package:outwego/core/services/auth_service.dart';
import 'package:outwego/core/services/social_sign_in_service.dart';
import 'package:outwego/features/auth/data/account_deletion_repository.dart';
import 'package:outwego/features/auth/logic/account_deletion_controller.dart';
import 'package:outwego/features/auth/logic/auth_controller.dart';
import 'package:outwego/main_providers.dart';

const me = 'me';

void main() {
  late FakeFirebaseFirestore db;
  late AccountDeletionRepository repo;
  late _MockStorage storage;
  late List<String> deletedFiles;

  setUp(() {
    db = FakeFirebaseFirestore();
    storage = _MockStorage();
    deletedFiles = [];
    when(() => storage.ref(any())).thenAnswer((call) {
      final path = call.positionalArguments.first as String;
      final ref = _MockReference();
      when(ref.delete).thenAnswer((_) async => deletedFiles.add(path));
      return ref;
    });
    repo = AccountDeletionRepository(firestore: db, storage: storage);
  });

  Future<void> journal(String groupId, String id, String author) =>
      db.collection('groups/$groupId/journal').doc(id).set({
        'authorUid': author,
        'day': '2026-10-30',
        'text': '',
        'photos': [
          {'path': 'trips/$groupId/journal/$id/0.jpg', 'url': 'u'},
        ],
      });

  Future<void> seedGroup(
    String id, {
    required List<String> members,
    required String owner,
    String? code,
  }) async {
    await db.collection('groups').doc(id).set({
      'groupId': id,
      'members': members,
      'ownerUid': owner,
      if (code != null) 'invite': {'code': code},
    });
    if (code != null) {
      await db.collection('inviteCodes').doc(code).set({
        'groupId': id,
        'title': 'Trip',
        'ownerName': 'Owner',
      });
    }
  }

  Future<Map<String, dynamic>?> groupDoc(String id) async =>
      (await db.collection('groups').doc(id).get()).data();

  Future<int> count(String path) async =>
      (await db.collection(path).get()).docs.length;

  group('leaveAllTrips', () {
    test('an owner with other members hands the trip to members[0]', () async {
      await seedGroup('g1',
          members: [me, 'early', 'late'], owner: me, code: 'ABC123');
      await db.collection('groups/g1/expenses').doc('e1').set({
        'title': 'Dinner',
        'paidBy': me,
        'participants': [me, 'early'],
      });

      await repo.leaveAllTrips(me);

      final data = await groupDoc('g1');
      expect(data!['members'], ['early', 'late']);
      expect(data['ownerUid'], 'early');
      // Expenses stay so the others' balances are still right.
      expect(await count('groups/g1/expenses'), 1);
      // The invite stays usable, without the leaving owner's name.
      final invite =
          (await db.collection('inviteCodes').doc('ABC123').get()).data();
      expect(invite!['groupId'], 'g1');
      expect(invite.containsKey('ownerName'), isFalse);
    });

    test('the owner alone retires the trip for server cleanup', () async {
      await seedGroup('solo', members: [me], owner: me, code: 'SOLO11');
      await seedGroup('other', members: ['x'], owner: 'x', code: 'OTHER1');

      await repo.leaveAllTrips(me);

      expect(await groupDoc('solo'), {'deleted': true, 'members': []});
      expect((await groupDoc('other'))?['ownerUid'], 'x');
    });

    test('leaving a shared trip deletes only my journal entries and photos',
        () async {
      await seedGroup('g3', members: ['owner', me], owner: 'owner');
      await journal('g3', 'mine', me);
      await journal('g3', 'theirs', 'owner');

      await repo.leaveAllTrips(me);

      final left = await db.collection('groups/g3/journal').get();
      expect(left.docs.map((d) => d.id), ['theirs']);
      expect(deletedFiles, ['trips/g3/journal/mine/0.jpg']);
      expect((await groupDoc('g3'))!['members'], ['owner']);
    });

    test('account cleanup ignores paths outside the journal entry', () async {
      await seedGroup('g', members: ['owner', me], owner: 'owner');
      await db.doc('groups/g/journal/mine').set({
        'authorUid': me,
        'photos': [
          {'path': 'trips/g/journal/mine/0.jpg'},
          {'path': 'trips/g/journal/other/0.jpg'},
          {'path': 'profile_images/unrelated.jpg'},
        ],
      });

      await repo.leaveAllTrips(me);

      expect(await count('groups/g/journal'), 0);
      expect(deletedFiles, ['trips/g/journal/mine/0.jpg']);
    });

    test('a plain member just leaves', () async {
      await seedGroup('g2',
          members: ['owner', me, 'friend'], owner: 'owner', code: 'MEMBER');
      await db.collection('groups/g2/ideas').doc('i1').set({'addedBy': me});

      await repo.leaveAllTrips(me);

      final data = await groupDoc('g2');
      expect(data!['members'], ['owner', 'friend']);
      expect(data['ownerUid'], 'owner');
      expect(await count('groups/g2/ideas'), 1);
      final invite =
          (await db.collection('inviteCodes').doc('MEMBER').get()).data();
      expect(invite!['ownerName'], 'Owner');
    });

    test('running twice is harmless', () async {
      await seedGroup('g1', members: [me, 'early'], owner: me);
      await repo.leaveAllTrips(me);
      await repo.leaveAllTrips(me);
      expect((await groupDoc('g1'))!['members'], ['early']);
    });
  });

  test('deletes only the user\'s reviews, solo swipes and profile', () async {
    Future<void> review(String placeId, String uid) => db
        .collection('places/$placeId/reviews')
        .doc(uid)
        .set({'uid': uid, 'placeId': placeId, 'rating': 5});
    await review('p1', me);
    await review('p2', me);
    await review('p1', 'someone');
    await db.collection('swipeResults').doc('${me}_p1').set({'userId': me});
    await db
        .collection('swipeResults')
        .doc('someone_p1')
        .set({'userId': 'someone'});
    await db.collection('users').doc(me).set({'uid': me});
    await db.collection('users').doc('someone').set({'uid': 'someone'});

    await repo.deleteReviews(me);
    await repo.deleteSoloSwipes(me);
    await repo.deleteUserDocument(me);

    expect(await count('places/p1/reviews'), 1);
    expect(await count('places/p2/reviews'), 0);
    expect(await count('swipeResults'), 1);
    expect((await db.collection('users').doc(me).get()).exists, isFalse);
    expect((await db.collection('users').doc('someone').get()).exists, isTrue);
  });

  group('AccountDeletionController', () {
    late _FakeAuthService auth;
    late _RecordingRepository deletion;
    late _FakeAuthController authController;
    late _FakeSocialSignIn social;
    late ProviderContainer container;

    void setUpWith({
      required DateTime lastSignIn,
      bool anonymous = false,
      String? provider,
    }) {
      auth = _FakeAuthService(_user(
          lastSignIn: lastSignIn, anonymous: anonymous, provider: provider));
      deletion = _RecordingRepository();
      authController = _FakeAuthController();
      social = _FakeSocialSignIn();
      container = ProviderContainer(overrides: [
        authServiceProvider.overrideWithValue(auth),
        socialSignInServiceProvider.overrideWithValue(social),
        accountDeletionRepositoryProvider.overrideWithValue(deletion),
        authControllerProvider.overrideWith(() => authController),
      ]);
      addTearDown(container.dispose);
    }

    AccountDeletionController controller() =>
        container.read(accountDeletionControllerProvider.notifier);

    test('asks for the password before deleting anything after an old login',
        () async {
      setUpWith(lastSignIn: DateTime.now().subtract(const Duration(days: 3)));

      final outcome = await controller().deleteAccount();

      expect(outcome, AccountDeletionOutcome.needsPassword);
      expect(deletion.calls, isEmpty);
      expect(auth.deleted, isFalse);
    });

    test('with the password: re-login, data, Auth user, then logout', () async {
      setUpWith(lastSignIn: DateTime.now().subtract(const Duration(days: 3)));

      final outcome = await controller().deleteAccount(password: 'secret');

      expect(outcome, AccountDeletionOutcome.deleted);
      expect(auth.reauthPasswords, ['secret']);
      expect(deletion.calls, [me]);
      expect(auth.deleted, isTrue);
      expect(authController.logouts, 1);
    });

    test('a wrong password is reported and nothing is deleted', () async {
      setUpWith(lastSignIn: DateTime.now().subtract(const Duration(days: 3)));
      auth.reauthError = FirebaseAuthException(code: 'invalid-credential');

      await expectLater(
          controller().deleteAccount(password: 'nope'),
          throwsA(isA<Exception>().having(
              (e) => e.toString(), 'message', contains('Wrong password'))));
      expect(deletion.calls, isEmpty);
      expect(auth.deleted, isFalse);
    });

    test('requires-recent-login from Firebase asks for the password', () async {
      setUpWith(lastSignIn: DateTime.now());
      auth.deleteError = FirebaseAuthException(code: 'requires-recent-login');

      final outcome = await controller().deleteAccount();

      expect(outcome, AccountDeletionOutcome.needsPassword);
      expect(authController.logouts, 0);
    });

    test('a guest is deleted without a password', () async {
      setUpWith(
          lastSignIn: DateTime.now().subtract(const Duration(days: 30)),
          anonymous: true);

      final outcome = await controller().deleteAccount();

      expect(outcome, AccountDeletionOutcome.deleted);
      expect(auth.reauthPasswords, isEmpty);
      expect(deletion.calls, [me]);
      expect(auth.deleted, isTrue);
      expect(authController.logouts, 1);
    });

    test('an Apple account confirms with Apple first, even after a fresh login',
        () async {
      setUpWith(lastSignIn: DateTime.now(), provider: 'apple.com');

      final outcome = await controller().deleteAccount();

      expect(outcome, AccountDeletionOutcome.needsReauthentication);
      expect(controller().reauthProvider, SocialProvider.apple);
      expect(deletion.calls, isEmpty);
      expect(auth.deleted, isFalse);
    });

    test('Apple: re-login, revoke the Apple token, delete, logout', () async {
      setUpWith(lastSignIn: DateTime.now(), provider: 'apple.com');
      social.result = SocialCredential(
        provider: SocialProvider.apple,
        credential: OAuthProvider('apple.com').credential(idToken: 't'),
        appleAuthorizationCode: 'code-1',
      );

      final outcome = await controller().deleteAccount(reauthenticate: true);

      expect(outcome, AccountDeletionOutcome.deleted);
      expect(auth.reauthCredentials, hasLength(1));
      expect(auth.revokedCodes, ['code-1']);
      expect(deletion.calls, [me]);
      expect(auth.deleted, isTrue);
      expect(authController.logouts, 1);
    });

    test('a failed Apple revoke does not stop the deletion', () async {
      setUpWith(lastSignIn: DateTime.now(), provider: 'apple.com');
      auth.revokeError = FirebaseAuthException(code: 'invalid-credential');
      social.result = SocialCredential(
        provider: SocialProvider.apple,
        credential: OAuthProvider('apple.com').credential(idToken: 't'),
        appleAuthorizationCode: 'code-1',
      );

      final outcome = await controller().deleteAccount(reauthenticate: true);

      expect(outcome, AccountDeletionOutcome.deleted);
      expect(auth.deleted, isTrue);
    });

    test('a Google account after a fresh login is deleted right away',
        () async {
      setUpWith(lastSignIn: DateTime.now(), provider: 'google.com');

      final outcome = await controller().deleteAccount();

      expect(outcome, AccountDeletionOutcome.deleted);
      expect(social.calls, 0);
      expect(auth.deleted, isTrue);
    });

    test('a Google account after an old login asks to confirm with Google',
        () async {
      setUpWith(
          lastSignIn: DateTime.now().subtract(const Duration(days: 3)),
          provider: 'google.com');

      expect(await controller().deleteAccount(),
          AccountDeletionOutcome.needsReauthentication);
      expect(controller().reauthProvider, SocialProvider.google);
      expect(deletion.calls, isEmpty);
    });

    test('closing the Google sheet deletes nothing', () async {
      setUpWith(
          lastSignIn: DateTime.now().subtract(const Duration(days: 3)),
          provider: 'google.com');

      final outcome = await controller().deleteAccount(reauthenticate: true);

      expect(outcome, AccountDeletionOutcome.canceled);
      expect(social.calls, 1);
      expect(deletion.calls, isEmpty);
      expect(auth.deleted, isFalse);
    });
  });
}

class _MockUser extends Mock implements User {}

class _MockStorage extends Mock implements FirebaseStorage {}

class _MockReference extends Mock implements Reference {}

class _MockMetadata extends Mock implements UserMetadata {}

class _MockUserInfo extends Mock implements UserInfo {}

User _user({
  required DateTime lastSignIn,
  bool anonymous = false,
  String? provider,
}) {
  final metadata = _MockMetadata();
  when(() => metadata.lastSignInTime).thenReturn(lastSignIn);
  final user = _MockUser();
  when(() => user.uid).thenReturn(me);
  when(() => user.isAnonymous).thenReturn(anonymous);
  when(() => user.email).thenReturn(anonymous ? null : 'me@example.com');
  when(() => user.metadata).thenReturn(metadata);
  final info = _MockUserInfo();
  when(() => info.providerId).thenReturn(provider ?? 'password');
  when(() => user.providerData).thenReturn(anonymous ? [] : [info]);
  return user;
}

class _FakeAuthService extends AuthService {
  _FakeAuthService(this.user);

  final User user;
  final reauthPasswords = <String>[];
  final reauthCredentials = <AuthCredential>[];
  final revokedCodes = <String>[];
  FirebaseAuthException? reauthError;
  FirebaseAuthException? deleteError;
  FirebaseAuthException? revokeError;
  bool deleted = false;

  @override
  Future<void> reauthenticateWithCredential(AuthCredential credential) async =>
      reauthCredentials.add(credential);

  @override
  Future<void> revokeAppleToken(String authorizationCode) async {
    if (revokeError != null) throw revokeError!;
    revokedCodes.add(authorizationCode);
  }

  @override
  User? get currentUser => deleted ? null : user;

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    if (reauthError != null) throw reauthError!;
    reauthPasswords.add(password);
  }

  @override
  Future<void> deleteCurrentUser() async {
    if (deleteError != null) throw deleteError!;
    deleted = true;
  }
}

class _RecordingRepository extends AccountDeletionRepository {
  final calls = <String>[];

  @override
  Future<void> deleteUserData(String uid) async => calls.add(uid);
}

class _FakeAuthController extends AuthController {
  int logouts = 0;

  @override
  Future<UserModel?> build() async => null;

  @override
  Future<void> logout() async => logouts++;
}

class _FakeSocialSignIn extends SocialSignInService {
  SocialCredential? result;
  int calls = 0;

  @override
  Future<SocialCredential?> signIn(SocialProvider provider) async {
    calls++;
    return result;
  }
}
