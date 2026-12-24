import '../../l10n/app_localizations.dart';

/// İstifadəçiyə göstərilən xətalar. Firebase kodları repository-də buna çevrilir.
enum AppFailure implements Exception {
  invalidCredentials,
  accountBlocked,
  tooManyAttempts,
  offline,
  emailTaken,
  notAllowed,
  invalidInput,
  notAvailable,
  unknown;

  String message(AppLocalizations l) => switch (this) {
    invalidCredentials => l.errorInvalidCredentials,
    accountBlocked => l.errorAccountBlocked,
    tooManyAttempts => l.errorTooManyAttempts,
    offline => l.errorOffline,
    emailTaken => l.errorEmailTaken,
    notAllowed => l.errorNotAllowed,
    invalidInput => l.errorInvalidInput,
    notAvailable => l.errorNotAvailable,
    unknown => l.errorUnknown,
  };
}
