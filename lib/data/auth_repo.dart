import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import 'kx_auth.dart';

/// Email and Google sign-in. KX Auth is in `kx_auth.dart`.
///
/// Firebase keeps one account per email address, so Google and a password with
/// the same address open the same account.
class AuthRepo {
  AuthRepo(this._auth);
  final FirebaseAuth _auth;

  static const _webClientId =
      '272241434563-b1rukgkpo8i424oap4sn2spior446frg.apps.googleusercontent.com';

  /// KX addresses look like email but are not mailboxes.
  static bool isEmail(String value) {
    final v = value.trim().toLowerCase();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v) &&
        !v.endsWith('@kxlabs.id');
  }

  User? get currentUser => _auth.currentUser;
  Stream<User?> get changes => _auth.authStateChanges();

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  /// Verifying the address lets other sign-in methods be connected, and keeps
  /// the password when the same person later uses Google.
  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await sendVerification();
    } catch (e) {
      debugPrint('Could not send the verification email: $e');
    }
  }

  Future<void> sendVerification() => currentUser!.sendEmailVerification();

  bool get emailVerified => currentUser?.emailVerified ?? false;

  /// Fetches the account again, for example after the email was verified.
  Future<void> reload() async {
    await currentUser?.reload();
    await currentUser?.getIdToken(true);
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return;
    }
    final credential = await _googleCredential();
    if (credential != null) await _auth.signInWithCredential(credential);
  }

  /// Adds Google to the signed-in account. False if cancelled.
  Future<bool> connectGoogle() async {
    if (kIsWeb) {
      await currentUser!.linkWithPopup(GoogleAuthProvider());
      return true;
    }
    final credential = await _googleCredential();
    if (credential == null) return false;
    await currentUser!.linkWithCredential(credential);
    return true;
  }

  Future<AuthCredential?> _googleCredential() async {
    final account = await GoogleSignIn(serverClientId: _webClientId).signIn();
    if (account == null) return null;
    final auth = await account.authentication;
    return GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
  }

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  UserInfo? _provider(String id) =>
      currentUser?.providerData.where((p) => p.providerId == id).firstOrNull;

  String? get googleEmail => _provider('google.com')?.email;

  bool get hasPassword => _provider('password') != null;

  /// Lets a Google account also sign in with its email and a password.
  Future<void> addPassword(String password) => currentUser!.linkWithCredential(
    EmailAuthProvider.credential(
      email: currentUser!.email!,
      password: password,
    ),
  );

  Future<void> changePassword(String current, String next) async {
    final user = currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: current),
    );
    await user.updatePassword(next);
  }

  static bool isWrongPassword(Object error) =>
      error is FirebaseAuthException &&
      const {
        'wrong-password',
        'invalid-credential',
        'invalid-login-credentials',
      }.contains(error.code);

  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {
        // Not signed in with Google.
      }
    }
    await _auth.signOut();
  }

  static String describe(Object error) {
    if (error is KxException) return error.message;
    if (error is http.ClientException || error is TimeoutException) {
      return KxAuth.describe(error);
    }
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'That email is not valid.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Wrong email or password.',
        'email-already-in-use' =>
          'That email already has an account. Sign in, use Google, or choose "Forgot password?".',
        'credential-already-in-use' =>
          'That sign-in already has its own PIGEON account.',
        'provider-already-linked' => 'That is already connected.',
        'requires-recent-login' =>
          'For your safety, sign out and sign in again first.',
        'weak-password' => 'Use at least 8 characters.',
        'network-request-failed' => 'No connection. Try again.',
        'too-many-requests' => 'Too many attempts. Wait a minute.',
        'popup-closed-by-user' ||
        'cancelled-popup-request' => 'Sign-in was cancelled.',
        _ => error.message ?? 'Sign-in failed.',
      };
    }
    return 'Something went wrong. Try again.';
  }
}
