import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // A getter, so tests can subclass AuthService without a Firebase app.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Like [authStateChanges], but also fires when a guest links an account.
  Stream<User?> userChanges() => _auth.userChanges();

  Future<User?> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  Future<User?> registerWithEmail(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return cred.user;
  }

  /// Invisible guest account. Requires the "Anonymous" sign-in provider to be
  /// enabled in the Firebase Console.
  Future<User?> signInAnonymously() async {
    final cred = await _auth.signInAnonymously();
    return cred.user;
  }

  /// Turns the signed-in guest into a real email account. The UID stays the
  /// same, so everything the guest saved stays attached to it.
  Future<User?> linkGuestWithEmail(String email, String password) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No guest session to upgrade.');
    }
    final cred = await user.linkWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
    return cred.user;
  }

  /// Signs in with a Google or Apple credential; creates the Firebase user
  /// on the first sign-in.
  Future<UserCredential> signInWithCredential(AuthCredential credential) =>
      _auth.signInWithCredential(credential);

  /// Turns the signed-in guest into a Google or Apple account, keeping the
  /// UID. Throws `credential-already-in-use` when that Google or Apple
  /// account already has its own Firebase user, `email-already-in-use` when
  /// its email has a password account. Also attaches Google/Apple to a
  /// signed-in password account.
  Future<UserCredential> linkGuestWithCredential(
      AuthCredential credential) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No guest session to upgrade.');
    }
    return user.linkWithCredential(credential);
  }

  /// Confirms the signed-in Google or Apple account again (before deletion).
  Future<void> reauthenticateWithCredential(AuthCredential credential) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    await user.reauthenticateWithCredential(credential);
  }

  /// Revokes the user's Apple tokens, so the app disappears from "Apps using
  /// Apple ID". Needs the Apple provider's code flow (Services ID, key) set
  /// up in the Firebase console.
  Future<void> revokeAppleToken(String authorizationCode) =>
      _auth.revokeTokenWithAuthorizationCode(authorizationCode);

  /// Sends Firebase's password reset email. [languageCode] sets the language
  /// of the email (e.g. "de"); the link opens Firebase's reset page.
  Future<void> sendPasswordResetEmail(
    String email, {
    String? languageCode,
  }) async {
    if (languageCode != null) await _auth.setLanguageCode(languageCode);
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> updateDisplayName(String displayName) async {
    await _auth.currentUser?.updateDisplayName(displayName);
  }

  /// Confirms the signed-in email account's password again. Firebase asks
  /// for this before deleting an account whose last sign-in is not recent.
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw StateError('Not authenticated');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  /// Deletes the signed-in Firebase Auth user (and with it the session).
  /// Throws `requires-recent-login` when the last sign-in is too old.
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not authenticated');
    await user.delete();
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
