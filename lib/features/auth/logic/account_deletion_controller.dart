import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/social_sign_in_service.dart';
import '../../../main_providers.dart';
import '../data/account_deletion_repository.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';

final accountDeletionRepositoryProvider =
    Provider<AccountDeletionRepository>((ref) => AccountDeletionRepository());

final accountDeletionControllerProvider =
    AsyncNotifierProvider<AccountDeletionController, void>(
        AccountDeletionController.new);

enum AccountDeletionOutcome {
  deleted,

  /// Firebase wants a recent sign-in: ask for the password and call
  /// [AccountDeletionController.deleteAccount] again with it.
  needsPassword,

  /// A Google or Apple account must confirm once more: explain why, then
  /// call [AccountDeletionController.deleteAccount] with
  /// `reauthenticate: true`, which opens the Google or Apple sheet.
  /// [AccountDeletionController.reauthProvider] says which one.
  needsReauthentication,

  /// The user closed the Google or Apple sheet; nothing was deleted.
  canceled,
}

/// Deletes the signed-in account (App Store guideline 5.1.1(v)): the user's
/// data via [AccountDeletionRepository], then the Firebase Auth user, then
/// starts a fresh guest session like a logout.
class AccountDeletionController extends AsyncNotifier<void> {
  /// Firebase rejects deleting an account whose last sign-in is older than
  /// about five minutes. Checked up front so the data is not deleted while
  /// the Auth user stays.
  static const recentSignIn = Duration(minutes: 5);

  @override
  Future<void> build() async {}

  AuthRepository get _auth => AuthRepository(ref.read(authServiceProvider));

  /// The Google or Apple provider of the signed-in account, if it has no
  /// password. Apple accounts always confirm before deletion, because only a
  /// fresh Apple sign-in yields the code that revokes the Apple token.
  SocialProvider? get reauthProvider {
    final user = _auth.firebaseUser;
    if (user == null || user.isAnonymous) return null;
    final ids = user.providerData.map((p) => p.providerId).toList();
    if (ids.contains('password')) return null;
    for (final id in ids) {
      final provider = SocialProvider.fromProviderId(id);
      if (provider != null) return provider;
    }
    return null;
  }

  /// Throws when the deletion fails; the error is also kept in [state].
  Future<AccountDeletionOutcome> deleteAccount({
    String? password,
    bool reauthenticate = false,
  }) async {
    state = const AsyncLoading();
    try {
      final outcome = await _delete(password, reauthenticate);
      state = const AsyncData(null);
      return outcome;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<AccountDeletionOutcome> _delete(
      String? password, bool reauthenticate) async {
    final user = _auth.firebaseUser;
    if (user == null) throw StateError('Not authenticated');
    final social = reauthProvider;
    final usesPassword = social == null &&
        !user.isAnonymous &&
        (user.email?.isNotEmpty ?? false);

    if (usesPassword) {
      if (password != null) {
        await _reauthenticate(password);
      } else if (!_signedInRecently(user)) {
        return AccountDeletionOutcome.needsPassword;
      }
    } else if (social != null) {
      if (reauthenticate) {
        final confirmed =
            await ref.read(socialSignInServiceProvider).signIn(social);
        if (confirmed == null) return AccountDeletionOutcome.canceled;
        await _auth.reauthenticateWithCredential(confirmed.credential);
        final code = confirmed.appleAuthorizationCode;
        if (code != null) await _revokeApple(code);
      } else if (social == SocialProvider.apple || !_signedInRecently(user)) {
        return AccountDeletionOutcome.needsReauthentication;
      }
    }

    // While still signed in: the token doc only lets its owner delete it.
    await ref.read(pushServiceProvider).unregister();
    await ref.read(accountDeletionRepositoryProvider).deleteUserData(user.uid);

    try {
      await _auth.deleteCurrentUser();
    } on FirebaseAuthException catch (e) {
      if (e.code != 'requires-recent-login') rethrow;
      // The data is gone already; after the password the cleanup runs again
      // (it is idempotent) and the Auth user is deleted.
      if (usesPassword) return AccountDeletionOutcome.needsPassword;
      if (social != null) return AccountDeletionOutcome.needsReauthentication;
      // A guest cannot sign in again. Its data is deleted, so only the
      // empty anonymous Auth user remains; signing out abandons it.
    }

    await ref.read(authControllerProvider.notifier).logout();
    return AccountDeletionOutcome.deleted;
  }

  /// Revoking fails when the Apple code flow (Services ID and key) is not
  /// set up in the Firebase console. The deletion still goes ahead: the
  /// user asked for it, and the data is what matters most.
  Future<void> _revokeApple(String code) async {
    try {
      await _auth.revokeAppleToken(code);
    } catch (e) {
      debugPrint('Revoking the Apple token failed: $e');
    }
  }

  bool _signedInRecently(User user) {
    final last = user.metadata.lastSignInTime;
    return last != null && DateTime.now().difference(last) < recentSignIn;
  }

  Future<void> _reauthenticate(String password) async {
    try {
      await _auth.reauthenticate(password);
    } on FirebaseAuthException catch (e) {
      const wrongPassword = {
        'wrong-password',
        'invalid-credential',
        'invalid-login-credentials',
        'INVALID_LOGIN_CREDENTIALS',
      };
      if (wrongPassword.contains(e.code)) throw Exception('Wrong password');
      rethrow;
    }
  }
}
