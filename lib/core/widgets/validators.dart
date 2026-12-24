import '../../l10n/app_localizations.dart';

/// Forma yoxlamaları. Son söz serverdədir, bunlar yalnız tez cavab üçündür.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? name(AppLocalizations l, String? value) {
    final length = value?.trim().length ?? 0;
    return length < 2 || length > 80 ? l.fieldNameError : null;
  }

  static String? email(AppLocalizations l, String? value) =>
      _email.hasMatch(value?.trim() ?? '') ? null : l.fieldEmailError;

  static String? password(AppLocalizations l, String? value) =>
      (value?.length ?? 0) < 8 ? l.fieldPasswordError : null;
}
