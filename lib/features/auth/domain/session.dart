import '../../company/domain/company.dart';
import 'app_user.dart';

sealed class Session {
  const Session();
}

class SignedOut extends Session {
  const SignedOut();
}

/// Hesab bağlıdır, profili yoxdur və ya şirkət dayandırılıb.
class NoAccess extends Session {
  const NoAccess({this.companyPaused = false});

  final bool companyPaused;
}

class SignedIn extends Session {
  const SignedIn(this.user, this.company);

  final AppUser user;
  final Company company;
}
