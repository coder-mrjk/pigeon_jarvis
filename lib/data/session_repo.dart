import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'models.dart';

@immutable
class DeviceSession {
  const DeviceSession(this.id, this.name, this.platform, this.lastActive);
  final String id;
  final String name;
  final String platform;
  final DateTime lastActive;
}

/// Linked devices: each sign-in registers itself; removing one signs it out.
class SessionRepo {
  SessionRepo(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  static const _prefsKey = 'pigeon_session_id';
  String? currentId;

  CollectionReference<Json> get _sessions =>
      _db.collection('users').doc(_uid).collection('sessions');

  Future<(String, String)> _device() async {
    try {
      final info = DeviceInfoPlugin();
      if (kIsWeb) {
        final web = await info.webBrowserInfo;
        return ('${web.browserName.name} browser', 'web');
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = await info.androidInfo;
        return ('${android.manufacturer} ${android.model}', 'android');
      }
    } catch (e) {
      debugPrint('Device info unavailable: $e');
    }
    return ('This device', defaultTargetPlatform.name);
  }

  Future<void> register() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_prefsKey}_$_uid';
    final id = prefs.getString(key) ?? const Uuid().v4();
    await prefs.setString(key, id);
    final (name, platform) = await _device();
    await _sessions.doc(id).set({
      'name': name,
      'platform': platform,
      'lastActive': FieldValue.serverTimestamp(),
    });
    currentId = id;
  }

  Stream<List<DeviceSession>> watch() => _sessions.snapshots().map(
    (s) => [
      for (final d in s.docs)
        DeviceSession(
          d.id,
          d.data()['name'] as String? ?? 'Device',
          d.data()['platform'] as String? ?? '',
          timeOf(d.data()['lastActive']),
        ),
    ]..sort((a, b) => b.lastActive.compareTo(a.lastActive)),
  );

  Future<void> revoke(String id) => _sessions.doc(id).delete();

  Future<void> removeCurrent() async {
    final id = currentId;
    currentId = null;
    if (id == null) return;
    await _sessions.doc(id).delete();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_prefsKey}_$_uid');
  }
}
