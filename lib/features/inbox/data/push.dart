import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/settings/locale_provider.dart';
import '../../auth/data/auth_repository.dart';

// getToken paketdə köhnəlmiş sayılır, amma yeni register() ayrıca Android ayarı
// və başqa göndərmə ünvanı (FID) tələb edir. Server hələ tokenlə göndərir.
// ignore_for_file: deprecated_member_use

/// Telefon bildirişləri yalnız canlı Android tətbiqində işləyir.
/// Web-də və emulyatorda tətbiq daxilindəki bildirişlər qalır.
final pushEnabledProvider = Provider<bool>(
  (ref) =>
      kReleaseMode &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android,
);

/// Giriş edən işçinin telefonunu serverə yazır, dil dəyişəndə yeniləyir.
final pushRegistrationProvider = Provider<void>((ref) {
  if (!ref.watch(pushEnabledProvider)) return;
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  final lang = ref.watch(localeProvider).languageCode;
  if (uid == null) return;
  final messaging = FirebaseMessaging.instance;
  final api = ref.watch(apiClientProvider);

  Future<void> register(String? token) async {
    if (token == null) return;
    try {
      await api.call('registerDevice', {'token': token, 'lang': lang});
    } on AppFailure catch (e) {
      // Növbəti açılışda yenidən cəhd olunur.
      debugPrint('push: $e');
    }
  }

  Future<void> start() async {
    try {
      await messaging.requestPermission();
      await register(await messaging.getToken());
    } on Exception catch (e) {
      // Google xidmətləri olmayan telefonda tətbiq bildirişsiz işləyir.
      debugPrint('push: $e');
    }
  }

  final refresh = messaging.onTokenRefresh.listen(register);
  ref.onDispose(refresh.cancel);
  unawaited(start());
});

/// Çıxışdan əvvəl telefonu serverdən silir ki, bildiriş yad əlinə düşməsin.
final signOutProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    if (ref.read(pushEnabledProvider)) {
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await ref
              .read(apiClientProvider)
              .call('removeDevice', {'token': token})
              .timeout(const Duration(seconds: 5));
        }
      } on Object catch (e) {
        debugPrint('push: $e');
      }
    }
    await ref.read(authRepositoryProvider).signOut();
  },
);

/// Bildirişə basanda açılacaq səhifə.
String? pushTarget(Map<String, dynamic> data) => switch (data) {
  {'chatId': final String chatId} => '/chat/$chatId',
  {'taskId': final String taskId} => '/tasks/$taskId',
  _ => null,
};
