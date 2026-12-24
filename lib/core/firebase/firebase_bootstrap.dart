import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Funksiyalar Firestore ilə eyni regiondadır.
FirebaseFunctions get firebaseFunctions =>
    FirebaseFunctions.instanceFor(region: 'europe-west3');

const _hostOverride = String.fromEnvironment('EMULATOR_HOST');

/// Android emulyatorunda kompüter 10.0.2.2 ünvanındadır. Real telefonda
/// `adb reverse` və `--dart-define=EMULATOR_HOST=127.0.0.1` istifadə olunur.
String get emulatorHost {
  if (_hostOverride.isNotEmpty) return _hostOverride;
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  return android ? '10.0.2.2' : '127.0.0.1';
}

/// Yalnız emulyator üçün saxta açarlar. "demo-" ID-si canlı Firebase-ə çıxmır.
/// Açar 'A' + 38 simvol olmalıdır: Android SDK başqa formatda funksiyanı
/// serverə göndərmədən rədd edir.
const _demoOptions = FirebaseOptions(
  apiKey: 'A-demo-key-emulator-only-00000000000000',
  appId: '1:000000000000:web:0000000000000000000000',
  messagingSenderId: '000000000000',
  projectId: 'demo-logi-ticket',
  storageBucket: 'demo-logi-ticket.appspot.com',
);

/// Debug və profile yalnız emulyatorla, release isə canlı layihə ilə işləyir.
Future<void> bootstrapFirebase() async {
  if (kReleaseMode) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return;
  }
  await Firebase.initializeApp(options: _demoOptions);
  final host = emulatorHost;
  await FirebaseAuth.instance.useAuthEmulator(
    host,
    9099,
    automaticHostMapping: false,
  );
  FirebaseFirestore.instance.useFirestoreEmulator(
    host,
    8080,
    automaticHostMapping: false,
  );
  firebaseFunctions.useFunctionsEmulator(
    host,
    5001,
    automaticHostMapping: false,
  );
  await FirebaseStorage.instance.useStorageEmulator(
    host,
    9199,
    automaticHostMapping: false,
  );
}
