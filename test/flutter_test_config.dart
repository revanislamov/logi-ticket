import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testlər real şriftlə ölçsün, saxta geniş test şrifti ilə yox.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bytes = File('assets/fonts/Onest.ttf').readAsBytesSync();
  await (FontLoader(
    'Onest',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  await testMain();
}
