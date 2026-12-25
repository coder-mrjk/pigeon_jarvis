import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'kx_browser_io.dart' if (dart.library.js_interop) 'kx_browser_web.dart';

const kxIssuer = String.fromEnvironment(
  'KX_ISSUER',
  defaultValue: 'https://kx-auth-two.vercel.app',
);

/// Client IDs are public. There is no secret in the app.
const kxClientId = kIsWeb
    ? 'mMOZyfrERdYzuSSkYZufkQnuGZbOYSMe'
    : 'BbzFNIqPKsYwtJgMwrtgylblbaQTjttT';

/// Address of the deployed `kx-helper/`. See docs/SETUP.md.
const kxHelperUrl = String.fromEnvironment(
  'KX_HELPER_URL',
  defaultValue: 'https://pigeon-kx.vercel.app/api/kx-login',
);

class KxException implements Exception {
  const KxException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// KX Auth™: the Karthix Labs sign-in, used through its own sign-in page.
///
/// The app gets a KX ID token, and the helper swaps it for a Firebase sign-in.
class KxAuth {
  KxAuth(this._auth, {required this.notify, http.Client? client})
    : _http = client ?? http.Client();
  final FirebaseAuth _auth;
  final http.Client _http;
  final void Function(String message) notify;

  static String? _callback;

  /// Call first in main(), before the router reads the address.
  static void readCallback() => _callback = takeKxCallback();

  /// The latest KX sign-in, kept in memory so it can be joined to another
  /// account. The helper refuses it after five minutes.
  String? _idToken;

  /// True while someone signs in to their existing account to add their KX ID.
  bool get joining => _joining;
  bool _joining = false;

  static bool isKxUser(String uid) => uid.startsWith('kx_');

  Future<void> signIn({bool create = false}) async {
    final idToken = await _authorize(create: create);
    if (idToken != null) await _enter(idToken);
  }

  /// Adds a KX ID to the account that is signed in. False if cancelled. On the
  /// web this leaves the page, and [finishRedirect] does the rest.
  Future<bool> connect() async {
    final idToken = await _authorize(connect: true);
    if (idToken == null) return false;
    await _connect(idToken);
    return true;
  }

  /// Web only: completes a sign-in when KX Auth sends the person back.
  Future<void> finishRedirect() async {
    final url = _callback;
    _callback = null;
    if (url == null) return;
    try {
      final result = await finishKx(kxIssuer, kxClientId, url);
      if (result == null) return notify('KX sign-in was cancelled.');
      if (!result.connect) return await _enter(result.idToken);
      if (await _auth.authStateChanges().first == null) {
        throw const KxException('Sign in to PIGEON first, then connect KX.');
      }
      notify('Connected to KX ID @${await _connect(result.idToken)}.');
    } catch (e) {
      notify(describe(e));
    }
  }

  /// The person already has a PIGEON account. They sign in to it next, and the
  /// KX ID they just used is added to it.
  Future<void> joinExisting() async {
    _joining = true;
    await _auth.signOut();
  }

  void cancelJoin() => _joining = false;

  Future<void> completeJoin(User user) async {
    if (!_joining || isKxUser(user.uid)) return;
    _joining = false;
    try {
      // Null after a page refresh; the helper then asks for KX again.
      notify('Connected to KX ID @${await _connect(_idToken ?? '')}.');
    } on KxException catch (e) {
      notify(
        e.message == 'Sign in with KX again.'
            ? 'KX is not connected yet. Open Settings, Sign-in methods.'
            : e.message,
      );
    } catch (e) {
      notify(describe(e));
    }
  }

  /// The KX username of the signed-in account, or null if none is connected.
  Future<String?> username() async =>
      (await _auth.currentUser?.getIdTokenResult())?.claims?['kxUsername']
          as String?;

  Future<String?> _authorize({bool create = false, bool connect = false}) {
    if (kxHelperUrl.isEmpty) {
      throw const KxException('KX sign-in is not switched on yet.');
    }
    return authorizeKx(kxIssuer, kxClientId, create: create, connect: connect);
  }

  Future<void> _enter(String idToken) async {
    _joining = false;
    _idToken = idToken;
    final reply = await _ask({'idToken': idToken});
    await _auth.signInWithCustomToken(reply['token'] as String);
  }

  Future<String> _connect(String idToken) async {
    final user = _auth.currentUser!;
    final reply = await _ask({
      'idToken': idToken,
      'firebaseToken': await user.getIdToken(true),
    });
    await user.getIdToken(true); // Picks up the KX username.
    return reply['connected'] as String;
  }

  Future<Map<String, dynamic>> _ask(Map<String, String?> body) async {
    final reply = await _http
        .post(
          Uri.parse(kxHelperUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 25));
    return readHelperReply(reply);
  }

  @visibleForTesting
  static Map<String, dynamic> readHelperReply(http.Response reply) {
    Object? data;
    try {
      data = jsonDecode(reply.body);
    } on FormatException {
      data = null;
    }
    if (reply.statusCode == 200 && data is Map<String, dynamic>) return data;
    final message = data is Map ? data['error'] : null;
    throw KxException(
      message is String ? message : 'KX sign-in failed. Try again.',
    );
  }

  static String describe(Object error) => switch (error) {
    KxException(:final message) => message,
    TimeoutException() ||
    http.ClientException() => 'No connection to KX sign-in. Try again.',
    _ => 'KX sign-in failed. Try again.',
  };
}
