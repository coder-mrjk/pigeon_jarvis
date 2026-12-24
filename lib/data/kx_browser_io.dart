import 'package:flutter_appauth/flutter_appauth.dart';

/// Also set in android/app/build.gradle.kts and ios/Runner/Info.plist.
const _redirect = 'com.karthixlabs.pigeon://oauth/callback';

/// Opens KX Auth. Returns the ID token, or null if the person closed the page.
Future<String?> authorizeKx(
  String issuer,
  String clientId, {
  required bool create,
  required bool connect,
}) async {
  try {
    final result = await const FlutterAppAuth().authorizeAndExchangeCode(
      AuthorizationTokenRequest(
        clientId,
        _redirect,
        issuer: issuer,
        scopes: const ['openid', 'profile', 'email'],
        promptValues: create ? const ['create'] : null,
      ),
    );
    return result.idToken;
  } on FlutterAppAuthUserCancelledException {
    return null;
  }
}

String? takeKxCallback() => null;

/// Only the web app comes back through a new page load.
Future<({String idToken, bool connect})?> finishKx(
  String issuer,
  String clientId,
  String url,
) async => null;
