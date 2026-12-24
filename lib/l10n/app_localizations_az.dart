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
}
