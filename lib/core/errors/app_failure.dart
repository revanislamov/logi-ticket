import '../../l10n/app_localizations.dart';

/// İstifadəçiyə göstərilən xətalar. Firebase və server kodları buna çevrilir.
enum AppFailure implements Exception {
  invalidCredentials,
  accountBlocked,
  tooManyAttempts,
  offline,
  usernameTaken,
  codeTaken,
  lastManager,
  inUse,
  changedMeanwhile,
  badPhoto,
  notAllowed,
  invalidInput,
  notAvailable,
  unknown;

  String message(AppLocalizations l) => switch (this) {
    invalidCredentials => l.errorInvalidCredentials,
    accountBlocked => l.errorAccountBlocked,
    tooManyAttempts => l.errorTooManyAttempts,
    offline => l.errorOffline,
    usernameTaken => l.errorUsernameTaken,
    codeTaken => l.errorCodeTaken,
    lastManager => l.errorLastManager,
    inUse => l.errorInUse,
    changedMeanwhile => l.errorChanged,
    badPhoto => l.errorBadPhoto,
    notAllowed => l.errorNotAllowed,
    invalidInput => l.errorInvalidInput,
    notAvailable => l.errorNotAvailable,
    unknown => l.errorUnknown,
  };
}
