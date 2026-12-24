import 'app_user.dart';

sealed class Session {
  const Session();
}

class SignedOut extends Session {
  const SignedOut();
}

/// Hesab var, amma bağlanıb və ya profili yoxdur.
class NoAccess extends Session {
  const NoAccess();
}

class SignedIn extends Session {
  const SignedIn(this.user);

  final AppUser user;
}
