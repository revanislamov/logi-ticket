import '../../l10n/app_localizations.dart';

/// Forma yoxlamaları. Son söz serverdədir, bunlar yalnız tez cavab üçündür.
abstract final class Validators {
  static final _login = RegExp(r'^[a-z0-9]+([._-][a-z0-9]+)*$');
  static final _code = RegExp(r'^[a-z0-9]{2,16}$');

  static String? name(AppLocalizations l, String? value) {
    final length = value?.trim().length ?? 0;
    return length < 2 || length > 80 ? l.fieldNameError : null;
  }

  static String? username(AppLocalizations l, String? value) {
    final v = value?.trim().toLowerCase() ?? '';
    return v.length >= 2 && v.length <= 30 && _login.hasMatch(v)
        ? null
        : l.fieldUsernameError;
  }

  /// Tam giriş adı: ad, nöqtə və şirkətin kodu.
  static String? fullLogin(AppLocalizations l, String? value) {
    final v = value?.trim().toLowerCase() ?? '';
    return v.length >= 2 && v.length <= 47 && _login.hasMatch(v)
        ? null
        : l.fieldUsernameError;
  }

  static String? code(AppLocalizations l, String? value) =>
      _code.hasMatch(value?.trim().toLowerCase() ?? '')
      ? null
      : l.fieldCodeError;

  static String? required(AppLocalizations l, String? value) =>
      (value?.trim() ?? '').isEmpty ? l.fieldRequired : null;

  static String? password(AppLocalizations l, String? value) =>
      (value?.length ?? 0) < 8 ? l.fieldPasswordError : null;
}
