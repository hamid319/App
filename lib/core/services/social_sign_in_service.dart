import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// The sign-in methods besides email and password.
enum SocialProvider {
  google('google.com', 'Google'),
  apple('apple.com', 'Apple');

  const SocialProvider(this.providerId, this.brandName);

  /// Firebase's provider id, as in `User.providerData`.
  final String providerId;

  /// The company name, the same in every language ("Continue with Apple").
  final String brandName;

  static SocialProvider? fromProviderId(String id) {
    for (final p in values) {
      if (p.providerId == id) return p;
    }
    return null;
  }
}

/// A Google or Apple sign-in the user just confirmed on the device, ready to
/// hand to Firebase Auth.
class SocialCredential {
  const SocialCredential({
    required this.provider,
    required this.credential,
    this.displayName,
    this.email,
    this.appleAuthorizationCode,
  });

  final SocialProvider provider;
  final AuthCredential credential;

  /// Apple sends the name only on the very first sign-in, so it must be
  /// saved then; Google sends it every time.
  final String? displayName;
  final String? email;

  /// Short-lived code Apple returns with every sign-in. Account deletion
  /// passes it to Firebase to revoke the Apple token (App Store 5.1.1(v)).
  final String? appleAuthorizationCode;
}

/// Runs the native Google and Apple sign-in sheets and turns the result into
/// a Firebase credential. Returns `null` when the user closes the sheet.
///
/// Google: Android reads the web client id from google-services.json
/// (`default_web_client_id`); iOS reads `GIDClientID` from Info.plist.
/// Apple: offered on iOS only, where it is native (and required by App
/// Store guideline 4.8 because Google sign-in is offered).
class SocialSignInService {
  Future<void>? _googleInit;

  /// Apple sign-in is shown only on iOS.
  bool get appleAvailable => !kIsWeb && Platform.isIOS;

  Future<void> _ensureGoogle() =>
      _googleInit ??= GoogleSignIn.instance.initialize();

  Future<SocialCredential?> signIn(SocialProvider provider) =>
      switch (provider) {
        SocialProvider.google => _google(),
        SocialProvider.apple => _apple(),
      };

  Future<SocialCredential?> _google() async {
    await _ensureGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw StateError('Google returned no ID token');
    return SocialCredential(
      provider: SocialProvider.google,
      credential: GoogleAuthProvider.credential(idToken: idToken),
      displayName: account.displayName,
      email: account.email,
    );
  }

  Future<SocialCredential?> _apple() async {
    // Firebase checks that the ID token carries the SHA-256 of this nonce,
    // so a stolen token cannot be replayed.
    final rawNonce = _nonce();
    final AuthorizationCredentialAppleID apple;
    try {
      apple = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
    final idToken = apple.identityToken;
    if (idToken == null) throw StateError('Apple returned no identity token');
    final name = [apple.givenName, apple.familyName]
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(' ');
    return SocialCredential(
      provider: SocialProvider.apple,
      credential: AppleAuthProvider.credentialWithIDToken(
        idToken,
        rawNonce,
        AppleFullPersonName(
          givenName: apple.givenName,
          familyName: apple.familyName,
        ),
      ),
      displayName: name.isEmpty ? null : name,
      email: apple.email,
      appleAuthorizationCode: apple.authorizationCode,
    );
  }

  /// Forgets the Google account on this device, so the next sign-in shows
  /// the account picker again. Apple keeps no session to clear.
  Future<void> signOut() async {
    if (_googleInit == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Google sign-out failed: $e');
    }
  }

  static String _nonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }
}
