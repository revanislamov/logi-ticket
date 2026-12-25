import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'locale';
const supportedLanguages = {
  'az': 'Azərbaycan',
  'ru': 'Русский',
  'en': 'English',
};

/// Cihazda saxlanmış dil. Tətbiq açılanda bir dəfə oxunur.
Future<String?> savedLanguage() async =>
    (await SharedPreferences.getInstance()).getString(_key);

final initialLanguageProvider = Provider<String?>((ref) => null);

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.watch(initialLanguageProvider);
    return Locale(supportedLanguages.containsKey(saved) ? saved! : 'az');
  }

  void change(String language) {
    state = Locale(language);
    unawaited(
      SharedPreferences.getInstance().then((p) => p.setString(_key, language)),
    );
  }
}
