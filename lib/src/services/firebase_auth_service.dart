import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final firebaseAuthProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService(FirebaseAuth.instance);
});

class FirebaseAuthService {
  final FirebaseAuth _auth;
  late final String _webClientId = '272241434563-b1rukgkpo8i424oap4sn2spior446frg.apps.googleusercontent.com';
  late final String _iosClientId = '272241434563-pgs2ircn2a36nrfb8n5t86g74dq8o4io.apps.googleusercontent.com';

  late final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb 
        ? _webClientId 
        : (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS)
            ? _iosClientId 
            : null,
    serverClientId: _webClientId,
  );

  FirebaseAuthService(this._auth);

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> createUserWithEmailAndPassword(String email, String password) async {
    return await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  /// Google Sign In — works on Web, Android, iOS
  Future<UserCredential?> signInWithGoogle() async {
    if (kIsWeb) {
      // Use Firebase's native popup on Web to support modern GIS standards and bypass COOP issues
      GoogleAuthProvider authProvider = GoogleAuthProvider();
      if (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android) {
        await _auth.signInWithRedirect(authProvider);
        return null; // Redirects the browser, app will reload
      } else {
        return await _auth.signInWithPopup(authProvider);
      }
    } else {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await _auth.signInWithCredential(credential);
    }
  }

  Future<void> signOut() async {
    // Sign out from Google as well so user can pick different account next time
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
    } catch (_) {
      // Google sign out may fail if user didn't sign in with Google — ignore
    }
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
