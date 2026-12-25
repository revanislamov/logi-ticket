import 'package:firebase_core/firebase_core.dart';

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
  locationDenied,
  locationOff,
  notAllowed,
  invalidInput,
  notAvailable,
  unknown;

  /// Firestore oxunuşunun xətası.
  static AppFailure ofRead(Object error) => switch (error) {
    final AppFailure e => e,
    FirebaseException(code: 'permission-denied') => notAllowed,
    FirebaseException(code: 'unavailable') => offline,
    _ => unknown,
  };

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
    locationDenied => l.errorLocationDenied,
    locationOff => l.errorLocationOff,
    notAllowed => l.errorNotAllowed,
    invalidInput => l.errorInvalidInput,
    notAvailable => l.errorNotAvailable,
    unknown => l.errorUnknown,
  };
}
