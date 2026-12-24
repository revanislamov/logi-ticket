// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get appTitle => 'Logi Ticket';

  @override
  String get companyName => 'Logi Group';

  @override
  String get statusNew => 'Yeni';

  @override
  String get statusOnWay => 'Yolda';

  @override
  String get statusInProgress => 'İşdə';

  @override
  String get statusDone => 'Bitdi';

  @override
  String get statusBlocked => 'Qaldı';

  @override
  String get actionLeaveOffice => 'Ofisdən çıxdım';

  @override
  String get actionStart => 'Başladım';

  @override
  String get actionFinish => 'Bitdi';

  @override
  String get actionBlock => 'Qaldı';

  @override
  String get actionReset => 'Yenidən başla';

  @override
  String get navTasks => 'Tapşırıqlar';

  @override
  String get navCalendar => 'Təqvim';

  @override
  String get navChat => 'Çat';

  @override
  String get navProfile => 'Profil';

  @override
  String get themeToggle => 'Açıq və ya tünd tema';

  @override
  String get categoryFire => 'Yanğın sistemi';

  @override
  String get categoryCamera => 'Kamera';

  @override
  String get categoryCable => 'Kabel';

  @override
  String get categoryServer => 'Server';

  @override
  String get categoryNetwork => 'Şəbəkə';

  @override
  String get categoryCheckup => 'Baxış';

  @override
  String get showcaseGreeting => 'Salam, Əli';

  @override
  String showcaseHeadline(int count) {
    return 'Bu gün $count tapşırığın var';
  }

  @override
  String get showcaseFlow => 'Tapşırığın gedişi';

  @override
  String get showcaseStatuses => 'Statuslar';

  @override
  String get showcaseIcons => 'İş növləri';

  @override
  String get showcaseNote => 'Qeyd';

  @override
  String get showcaseNoteHint => 'Nə edildi, nə dəyişdirildi?';

  @override
  String get sampleFireTitle => 'Tüstü detektorlarını dəyiş';

  @override
  String get sampleFirePlace => 'Gənclik Mall, 3-cü mərtəbə';

  @override
  String get sampleCameraTitle => 'Giriş kamerasını quraşdır';

  @override
  String get sampleCameraPlace => 'Nizami küçəsi 24, əsas giriş';

  @override
  String get sampleServerTitle => 'Server şkafında kabelləri yığ';

  @override
  String get sampleServerPlace => 'Port Baku, texniki otaq';

  @override
  String get sampleCheckupTitle => 'Aylıq yanğın sistemi baxışı';

  @override
  String get sampleCheckupPlace => 'Xətai anbarı, açar gözlənilir';

  @override
  String get navUsers => 'İşçilər';

  @override
  String get back => 'Geri';

  @override
  String get signOut => 'Çıxış';

  @override
  String get roleDirector => 'Müdir';

  @override
  String get roleItLead => 'IT Lead';

  @override
  String get roleTechLead => 'Texniklərin başçısı';

  @override
  String get roleIt => 'IT';

  @override
  String get roleTechnician => 'Texnik';

  @override
  String get roleSales => 'Satış';

  @override
  String get loginTitle => 'Daxil ol';

  @override
  String get loginAction => 'Daxil ol';

  @override
  String get loginHelp =>
      'Hesabı müdir açır. Parolu unutmusansa, müdirə de, yenisini versin.';

  @override
  String get noAccessTitle => 'Hesabın bağlıdır';

  @override
  String get noAccessBody =>
      'Tətbiqə giriş icazən yoxdur. Səhv olduğunu düşünürsənsə, müdirə de.';

  @override
  String get fieldEmail => 'E-poçt';

  @override
  String get fieldEmailError => 'E-poçtu düzgün yaz, məsələn: ad@logi.az';

  @override
  String get fieldPassword => 'Parol';

  @override
  String get fieldPasswordEmpty => 'Parolu yaz';

  @override
  String get fieldPasswordError => 'Parol ən azı 8 simvol olmalıdır';

  @override
  String get fieldPasswordHelper =>
      'Ən azı 8 simvol. Bu parolu işçiyə özün deyirsən.';

  @override
  String get fieldFirstPassword => 'İlk parol';

  @override
  String get fieldNewPassword => 'Yeni parol';

  @override
  String get fieldNewPasswordHelper =>
      'Dəyişmirsənsə, boş saxla. Dəyişəndə işçi yenidən daxil olmalıdır.';

  @override
  String get passwordShow => 'Parolu göstər';

  @override
  String get passwordHide => 'Parolu gizlət';

  @override
  String get fieldName => 'Ad və soyad';

  @override
  String get fieldNameError => 'Ad 2-80 simvol olmalıdır';

  @override
  String get fieldRole => 'Rol';

  @override
  String homeGreeting(String name) {
    return 'Salam, $name';
  }

  @override
  String get tasksEmptyTitle => 'Tapşırıq yoxdur';

  @override
  String get tasksEmptyBody => 'Sənə tapşırıq veriləndə burada görünəcək.';

  @override
  String get usersTitle => 'İşçilər';

  @override
  String get userAdd => 'İşçi əlavə et';

  @override
  String get userNewTitle => 'Yeni işçi';

  @override
  String get userCreateAction => 'Hesabı aç';

  @override
  String get userSaveAction => 'Yadda saxla';

  @override
  String get userCreated => 'Hesab açıldı';

  @override
  String get userSaved => 'Yadda saxlanıldı';

  @override
  String get userBlocked => 'Bağlı';

  @override
  String get userActive => 'Hesab açıqdır';

  @override
  String get userActiveHelp => 'Söndürsən, işçi dərhal tətbiqdən çıxarılır.';

  @override
  String get userNotFoundTitle => 'İşçi tapılmadı';

  @override
  String get userNotFoundBody => 'Bu hesab siyahıda yoxdur.';

  @override
  String get errorInvalidCredentials => 'E-poçt və ya parol səhvdir.';

  @override
  String get errorAccountBlocked => 'Hesabın bağlıdır. Müdirə de.';

  @override
  String get errorTooManyAttempts =>
      'Çox cəhd etdin. Bir neçə dəqiqə gözlə, sonra yenidən yoxla.';

  @override
  String get errorOffline =>
      'İnternet yoxdur. Bağlantını yoxla və yenidən cəhd et.';

  @override
  String get errorEmailTaken => 'Bu e-poçtla hesab artıq var.';

  @override
  String get errorNotAllowed => 'Bunu etməyə icazən yoxdur.';

  @override
  String get errorInvalidInput =>
      'Məlumatı yoxla: sahələrdən biri düzgün deyil.';

  @override
  String get errorNotAvailable => 'Bu əməliyyat serverdə hələ açılmayıb.';

  @override
  String get errorUnknown => 'Alınmadı. Yenidən cəhd et.';
}
