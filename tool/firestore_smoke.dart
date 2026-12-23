// Firestore emulyatoruna yazıb oxuyur, nəticəni ekranda göstərir.
// Qaydalar bağlı olanda "permission-denied" gözlənilir.
//   flutter run -t tool/firestore_smoke.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:logi_ticket/core/firebase/firebase_bootstrap.dart';

Future<String> _check() async {
  try {
    await bootstrapFirebase();
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    final doc = FirebaseFirestore.instance.doc('_smoke/$platform');
    final value =
        'Şəbəkə yoxlaması $platform ${DateTime.now().toIso8601String()}';
    await doc.set({'value': value}).timeout(const Duration(seconds: 20));
    final read = await doc
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    return read.data()?['value'] == value
        ? 'SMOKE OK: $value'
        : 'SMOKE MISMATCH';
  } on FirebaseException catch (e) {
    return 'SMOKE DENIED: ${e.code}';
  } on Object catch (e) {
    return 'SMOKE ERROR: $e';
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final result = await _check();
  debugPrint(result);
  runApp(
    ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Center(
        child: Text(
          result,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF000000), fontSize: 18),
        ),
      ),
    ),
  );
}
