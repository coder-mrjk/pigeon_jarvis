import 'dart:js_interop';

/// web/kx/kx.js
extension type _Kx(JSObject _) implements JSObject {
  external JSPromise<JSAny?> signIn(
    String issuer,
    String clientId,
    bool create,
    bool connect,
  );
  external JSPromise<_Finished> finish(
    String issuer,
    String clientId,
    String url,
  );
}

extension type _Finished(JSObject _) implements JSObject {
  external String? get idToken;
  external bool? get connect;
  external String? get error;
}

@JS('history.replaceState')
external void _replaceState(JSAny? state, String title, String url);

/// The address KX Auth sent the person back to, or null for a normal start.
/// Removes it from the address bar, because its code works only once.
String? takeKxCallback() {
  final url = Uri.base;
  if (url.path != '/callback') return null;
  _replaceState(null, '', '/');
  return url.toString();
}

Future<_Kx> _load() async =>
    _Kx(await importModule('${Uri.base.origin}/kx/kx.js'.toJS).toDart);

/// Leaves for KX Auth. Returns null only if the person comes back with the
/// browser's Back button.
Future<String?> authorizeKx(
  String issuer,
  String clientId, {
  required bool create,
  required bool connect,
}) async {
  await (await _load()).signIn(issuer, clientId, create, connect).toDart;
  return null;
}

/// Reads KX Auth's answer from the page address. Null if the person cancelled.
Future<({String idToken, bool connect})?> finishKx(
  String issuer,
  String clientId,
  String url,
) async {
  final result = await (await _load()).finish(issuer, clientId, url).toDart;
  if (result.error == 'cancelled') return null;
  final idToken = result.idToken;
  if (idToken == null) throw Exception('KX sign-in failed');
  return (idToken: idToken, connect: result.connect ?? false);
}
