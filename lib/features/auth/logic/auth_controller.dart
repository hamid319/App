import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/models/user_model.dart';
import '../../../core/services/social_sign_in_service.dart';
import '../../../features/profile/data/profile_repository.dart';
import '../data/auth_repository.dart';
import '../../../main_providers.dart';

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserModel?>(AuthController.new);

/// A Google or Apple sign-in whose email already belongs to an Out We Go
/// account with a password. [AuthController.linkWithPassword] signs into that
/// account and attaches [credential], so both ways work from then on.
class PendingSocialLink {
  const PendingSocialLink({
    required this.email,
    required this.credential,
    required this.social,
  });

  final String email;
  final AuthCredential credential;
  final SocialCredential social;

  SocialProvider get provider => social.provider;
}

/// State is `null` only when nobody is signed in AND the guest session could
/// not be started (e.g. Anonymous Auth disabled in the Console). The router
/// then falls back to the login screen. A guest is a [UserModel] with
/// `isAnonymous == true`.
class AuthController extends AsyncNotifier<UserModel?> {
  late final AuthRepository _authRepo;
  late final ProfileRepository _profileRepo;
  StreamSubscription<User?>? _authSubscription;
  bool _socialSignInRunning = false;

  @override
  Future<UserModel?> build() async {
    _authRepo = AuthRepository(ref.read(authServiceProvider));
    _profileRepo = ref.read(profileRepositoryProvider);

    ref.onDispose(() {
      _authSubscription?.cancel();
    });

    _authSubscription =
        _authRepo.authStateChanges().listen((firebaseUser) async {
      // Delay state update to avoid modifying provider during widget build
      unawaited(Future.microtask(() async {
        if (firebaseUser != null) {
          // signInWith sets the state itself once the profile (and Apple's
          // one-time name) is saved; hydrating earlier would mirror an empty
          // name to publicProfiles.
          if (_socialSignInRunning) return;
          final current = state.value;
          if (current != null &&
              current.uid == firebaseUser.uid &&
              current.isAnonymous == firebaseUser.isAnonymous) {
            return;
          }
          state = AsyncData(await _hydrate(firebaseUser));
        } else {
          state = const AsyncData(null);
        }
      }));
    });

    final currentUser = _authRepo.firebaseUser;
    if (currentUser != null) {
      return _hydrate(currentUser);
    }

    return _startGuestSession();
  }

  bool get isGuest => state.value?.isAnonymous ?? false;

  Future<UserModel?> _startGuestSession() async {
    try {
      final guest = await _authRepo.signInAsGuest();
      if (guest == null) return null;
      return await _hydrate(guest);
    } catch (e) {
      // operation-not-allowed / admin-restricted-operation mean the Anonymous
      // provider is off in the Firebase Console. Returning null sends the
      // user to the login screen, the pre-guest-mode behaviour.
      debugPrint('Guest sign-in unavailable: $e');
      return null;
    }
  }

  Future<UserModel> _hydrate(User firebaseUser) async {
    if (firebaseUser.isAnonymous) {
      try {
        // Rules only allow creating the caller's own /users doc; liking and
        // favoriting use update(), which needs the doc to exist.
        await _profileRepo.ensureUserProfile(UserModel(
          uid: firebaseUser.uid,
          email: '',
          createdAt: DateTime.now(),
        ));
      } catch (e) {
        debugPrint('Could not create guest profile: $e');
      }
    }
    final userModel = await _profileRepo.getUserProfile(firebaseUser.uid);
    final hydrated = userModel.copyWith(
      email: firebaseUser.email ?? userModel.email,
      // The profile holds renames; the Auth name is only set at sign-up.
      displayName: userModel.displayName ?? firebaseUser.displayName,
      isAnonymous: firebaseUser.isAnonymous,
    );
    if (!firebaseUser.isAnonymous) {
      // Fills publicProfiles for accounts made before it existed, so trip
      // members see this name. One small write per start, not awaited.
      unawaited(_profileRepo.syncPublicProfile(hydrated).catchError(
          (Object e) => debugPrint('Public profile sync failed: $e')));
    }
    return hydrated;
  }

  /// Signs into an existing account. When called as a guest, the guest
  /// session is replaced: its swipes and likes stay with the old anonymous
  /// UID and are not carried over. That is intended; only [signup] merges.
  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      final user = await _authRepo.login(email, password);
      if (user != null) {
        state = AsyncData(await _hydrate(user));
      } else {
        state = const AsyncData(null);
      }
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  /// Creates an account. A guest is upgraded in place via linkWithCredential
  /// so UID, swipe history and favorites are kept.
  Future<void> signup(String email, String password,
      {String? displayName}) async {
    state = const AsyncLoading();
    try {
      final current = _authRepo.firebaseUser;
      final isUpgrade = current != null && current.isAnonymous;
      final user = isUpgrade
          ? await _authRepo.upgradeGuest(email, password)
          : await _authRepo.signup(email, password);
      if (user == null) {
        state = const AsyncData(null);
        return;
      }

      if (displayName != null && displayName.isNotEmpty) {
        try {
          await _authRepo.updateDisplayName(displayName);
        } catch (e) {
          debugPrint('Could not set display name: $e');
        }
      }

      if (isUpgrade) {
        // Merge so the guest's favorites and groups survive the upgrade.
        await _profileRepo.upsertUserProfile(user.uid, {
          'email': user.email ?? email,
          'displayName': displayName ?? user.displayName,
        });
        final profile = await _profileRepo.getUserProfile(user.uid);
        state = AsyncData(profile.copyWith(
          email: user.email ?? email,
          displayName: displayName ?? user.displayName,
          isAnonymous: false,
        ));
        return;
      }

      final newUserModel = UserModel(
        uid: user.uid,
        email: user.email ?? '',
        displayName: displayName ?? user.displayName,
        favorites: [],
        groups: [],
        createdAt: DateTime.now(),
      );
      await _profileRepo.createUserProfile(newUserModel);
      state = AsyncData(newUserModel);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  /// Signs in (or up) with Google or Apple. One button does both, like most
  /// apps: the first sign-in creates the account.
  ///
  /// A guest is upgraded in place (UID, favorites and trips kept). When that
  /// Google/Apple account already has an Out We Go account, it signs into
  /// that one instead and the guest's data stays behind, as with [login].
  /// Closing the Google/Apple sheet restores the previous state, no error.
  ///
  /// When the email already has a password account, the previous state is
  /// restored and a [PendingSocialLink] is returned: the UI asks for that
  /// password and calls [linkWithPassword].
  Future<PendingSocialLink?> signInWith(SocialProvider provider) async {
    final previous = state;
    state = const AsyncLoading();
    _socialSignInRunning = true;
    SocialCredential? social;
    try {
      social = await ref.read(socialSignInServiceProvider).signIn(provider);
      if (social == null) {
        state = previous;
        return null;
      }

      final current = _authRepo.firebaseUser;
      if (current != null && current.isAnonymous) {
        try {
          final linked =
              await _authRepo.upgradeGuestWithCredential(social.credential);
          final user = linked.user!;
          await _saveSocialName(user, social);
          // Merge so the guest's favorites and groups survive the upgrade.
          await _profileRepo.upsertUserProfile(user.uid, {
            'email': user.email ?? social.email ?? '',
            'displayName': user.displayName ?? social.displayName,
          });
          state = AsyncData(await _hydrate(user));
          return null;
        } on FirebaseAuthException catch (e) {
          if (e.code != 'credential-already-in-use') rethrow;
          // Apple's nonce allows one use; Firebase hands back a fresh one.
          final signedIn = await _authRepo
              .signInWithCredential(e.credential ?? social.credential);
          state = AsyncData(await _finishSocialSignIn(signedIn.user!, social));
          return null;
        }
      }

      final signedIn = await _authRepo.signInWithCredential(social.credential);
      state = AsyncData(await _finishSocialSignIn(signedIn.user!, social));
      return null;
    } on FirebaseAuthException catch (e, st) {
      final pending = social == null ? null : _pendingLink(e, social);
      if (pending != null) {
        state = previous;
        return pending;
      }
      state = AsyncError(e, st);
      return null;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    } finally {
      _socialSignInRunning = false;
    }
  }

  /// Firebase allows one account per email. Signing in reports
  /// account-exists-with-different-credential; linking a guest reports
  /// email-already-in-use.
  static PendingSocialLink? _pendingLink(
      FirebaseAuthException e, SocialCredential social) {
    if (e.code != 'account-exists-with-different-credential' &&
        e.code != 'email-already-in-use') {
      return null;
    }
    final email = e.email ?? social.email;
    if (email == null || email.isEmpty) return null;
    return PendingSocialLink(
      email: email,
      credential: e.credential ?? social.credential,
      social: social,
    );
  }

  /// Signs into the existing password account of [pending] and attaches the
  /// Google/Apple sign-in to it. A wrong password rethrows the
  /// [FirebaseAuthException] and restores the previous state, so the UI can
  /// ask again. As with [login], a guest's own data stays behind.
  Future<void> linkWithPassword(
      PendingSocialLink pending, String password) async {
    final previous = state;
    state = const AsyncLoading();
    _socialSignInRunning = true;
    try {
      final user = await _authRepo.login(pending.email, password);
      if (user == null) throw StateError('Sign-in returned no user');
      try {
        await _authRepo.linkCredential(pending.credential);
      } on FirebaseAuthException catch (e) {
        // Signed in with the password all the same; the next Google/Apple
        // tap offers the link again.
        debugPrint('Could not link ${pending.provider.brandName}: ${e.code}');
      }
      final current = _authRepo.firebaseUser ?? user;
      state = AsyncData(await _finishSocialSignIn(current, pending.social));
    } on FirebaseAuthException {
      state = previous;
      rethrow;
    } catch (e, st) {
      state = AsyncError(e, st);
    } finally {
      _socialSignInRunning = false;
    }
  }

  Future<UserModel> _finishSocialSignIn(
      User user, SocialCredential social) async {
    await _saveSocialName(user, social);
    user = _authRepo.firebaseUser ?? user;
    // Creates /users/{uid} on the first sign-in; no-op afterwards.
    await _profileRepo.ensureUserProfile(UserModel(
      uid: user.uid,
      email: user.email ?? social.email ?? '',
      displayName: user.displayName ?? social.displayName,
      createdAt: DateTime.now(),
    ));
    return _hydrate(user);
  }

  /// Apple gives the name only once, so it goes into the Auth profile right
  /// away. An existing name (set by the user or by Google) is kept.
  Future<void> _saveSocialName(User user, SocialCredential social) async {
    final name = social.displayName;
    if (name == null || name.isEmpty) return;
    if (user.displayName != null && user.displayName!.isNotEmpty) return;
    try {
      await _authRepo.updateDisplayName(name);
      await user.reload();
    } catch (e) {
      debugPrint('Could not set display name: $e');
    }
  }

  /// Signs out and drops straight back into a fresh guest session.
  Future<void> logout() async {
    await ref.read(pushServiceProvider).unregister();
    await ref.read(socialSignInServiceProvider).signOut();
    await _authRepo.logout();
    state = const AsyncData(null);
    final guest = await _startGuestSession();
    state = AsyncData(guest);
  }
}
