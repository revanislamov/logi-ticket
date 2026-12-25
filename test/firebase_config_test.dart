import 'dart:io';

import 'package:area_ticket/firebase_options.dart';
import 'package:flutter_test/flutter_test.dart';

// Android Firebase-i firebase.xml ilə özü başladır. Dart dəyərləri ondan
// fərqlənsə, release "duplicate-app" xətası ilə açılış ekranında qalır.
void main() {
  test('Android-in Firebase dəyərləri Dart ilə eynidir', () {
    final xml = File(
      'android/app/src/release/res/values/firebase.xml',
    ).readAsStringSync();
    String? value(String name) =>
        RegExp('name="$name"[^>]*>([^<]*)<').firstMatch(xml)?.group(1);

    const options = DefaultFirebaseOptions.android;
    expect(value('google_app_id'), options.appId);
    expect(value('google_api_key'), options.apiKey);
    expect(value('gcm_defaultSenderId'), options.messagingSenderId);
    expect(value('project_id'), options.projectId);
    expect(value('google_storage_bucket'), options.storageBucket);
  });
}
