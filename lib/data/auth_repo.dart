import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// KX Auth™ — sign-in for Karthix Labs apps.
///
/// Accepts an email address or a KX ID. A KX ID maps to `name@kxlabs.id`,
/// which has no mailbox, so those accounts cannot reset a forgotten password.
class AuthRepo {
  AuthRepo(this._auth);
  final FirebaseAuth _auth;

  static const _webClientId =
      '272241434563-b1rukgkpo8i424oap4sn2spior446frg.apps.googleusercontent.com';
  static const kxDomain = 'kxlabs.id';

  static String emailFor(String identifier) {
    var value = identifier.trim().toLowerCase();
    if (value.startsWith('@')) value = value.substring(1);
    return value.contains('@') ? value : '$value@$kxDomain';
  }

  static bool isKxId(String identifier) =>
      emailFor(identifier).endsWith('@$kxDomain');

  User? get currentUser => _auth.currentUser;
  Stream<User?> get changes => _auth.authStateChanges();

  Future<void> signIn(String identifier, String password) =>
      _auth.signInWithEmailAndPassword(
        email: emailFor(identifier),
        password: password,
      );

  Future<void> register(String identifier, String password) =>
      _auth.createUserWithEmailAndPassword(
        email: emailFor(identifier),
        password: password,
      );

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return;
    }
    final account = await GoogleSignIn(serverClientId: _webClientId).signIn();
    if (account == null) return;
    final auth = await account.authentication;
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      ),
    );
  }

  Future<void> resetPassword(String identifier) =>
      _auth.sendPasswordResetEmail(email: emailFor(identifier));

  /// False for people who only sign in with Google.
  bool get hasPassword =>
      currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;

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
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'That email or KX ID is not valid.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => 'Wrong email, KX ID or password.',
        'email-already-in-use' => 'That account already exists. Sign in.',
        'weak-password' => 'Use at least 8 characters.',
        'network-request-failed' => 'No connection. Try again.',
        'too-many-requests' => 'Too many attempts. Wait a minute.',
        'popup-closed-by-user' => 'Sign-in was cancelled.',
        _ => error.message ?? 'Sign-in failed.',
      };
    }
    return 'Something went wrong. Try again.';
  }
}
