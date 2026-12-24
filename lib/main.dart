import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/kx_auth.dart';
import 'firebase_options.dart';

/// Run against local emulators with:
/// flutter run --dart-define=USE_EMULATOR=true
const _useEmulator = bool.fromEnvironment('USE_EMULATOR');

Future<void> main() async {
  KxAuth.readCallback();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: _useEmulator
        ? DefaultFirebaseOptions.currentPlatform.copyWith(
            projectId: 'demo-pigeon',
          )
        : DefaultFirebaseOptions.currentPlatform,
  );
  if (_useEmulator) {
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  }
  runApp(const ProviderScope(child: PigeonApp()));
}
