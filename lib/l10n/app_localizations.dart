import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_az.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('az')];

  /// No description provided for @appTitle.
  ///
  /// In az, this message translates to:
  /// **'Logi Ticket'**
  String get appTitle;

  /// No description provided for @companyName.
  ///
  /// In az, this message translates to:
  /// **'Logi Group'**
  String get companyName;

  /// No description provided for @statusNew.
  ///
  /// In az, this message translates to:
  /// **'Yeni'**
  String get statusNew;

  /// No description provided for @statusOnWay.
  ///
  /// In az, this message translates to:
  /// **'Yolda'**
  String get statusOnWay;

  /// No description provided for @statusInProgress.
  ///
  /// In az, this message translates to:
  /// **'İşdə'**
  String get statusInProgress;

  /// No description provided for @statusDone.
  ///
  /// In az, this message translates to:
  /// **'Bitdi'**
  String get statusDone;

  /// No description provided for @statusBlocked.
  ///
  /// In az, this message translates to:
  /// **'Qaldı'**
  String get statusBlocked;

  /// No description provided for @actionLeaveOffice.
  ///
  /// In az, this message translates to:
  /// **'Ofisdən çıxdım'**
  String get actionLeaveOffice;

  /// No description provided for @actionStart.
  ///
  /// In az, this message translates to:
  /// **'Başladım'**
  String get actionStart;

  /// No description provided for @actionFinish.
  ///
  /// In az, this message translates to:
  /// **'Bitdi'**
  String get actionFinish;

  /// No description provided for @actionBlock.
  ///
  /// In az, this message translates to:
  /// **'Qaldı'**
  String get actionBlock;

  /// No description provided for @actionReset.
  ///
  /// In az, this message translates to:
  /// **'Yenidən başla'**
  String get actionReset;

  /// No description provided for @navTasks.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıqlar'**
  String get navTasks;

  /// No description provided for @navCalendar.
  ///
  /// In az, this message translates to:
  /// **'Təqvim'**
  String get navCalendar;

  /// No description provided for @navChat.
  ///
  /// In az, this message translates to:
  /// **'Çat'**
  String get navChat;

  /// No description provided for @navProfile.
  ///
  /// In az, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @themeToggle.
  ///
  /// In az, this message translates to:
  /// **'Açıq və ya tünd tema'**
  String get themeToggle;

  /// No description provided for @categoryFire.
  ///
  /// In az, this message translates to:
  /// **'Yanğın sistemi'**
  String get categoryFire;

  /// No description provided for @categoryCamera.
  ///
  /// In az, this message translates to:
  /// **'Kamera'**
  String get categoryCamera;

  /// No description provided for @categoryCable.
  ///
  /// In az, this message translates to:
  /// **'Kabel'**
  String get categoryCable;

  /// No description provided for @categoryServer.
  ///
  /// In az, this message translates to:
  /// **'Server'**
  String get categoryServer;

  /// No description provided for @categoryNetwork.
  ///
  /// In az, this message translates to:
  /// **'Şəbəkə'**
  String get categoryNetwork;

  /// No description provided for @categoryCheckup.
  ///
  /// In az, this message translates to:
  /// **'Baxış'**
  String get categoryCheckup;

  /// No description provided for @showcaseGreeting.
  ///
  /// In az, this message translates to:
  /// **'Salam, Əli'**
  String get showcaseGreeting;

  /// No description provided for @showcaseHeadline.
  ///
  /// In az, this message translates to:
  /// **'Bu gün {count} tapşırığın var'**
  String showcaseHeadline(int count);

  /// No description provided for @showcaseFlow.
  ///
  /// In az, this message translates to:
  /// **'Tapşırığın gedişi'**
  String get showcaseFlow;

  /// No description provided for @showcaseStatuses.
  ///
  /// In az, this message translates to:
  /// **'Statuslar'**
  String get showcaseStatuses;

  /// No description provided for @showcaseIcons.
  ///
  /// In az, this message translates to:
  /// **'İş növləri'**
  String get showcaseIcons;

  /// No description provided for @showcaseNote.
  ///
  /// In az, this message translates to:
  /// **'Qeyd'**
  String get showcaseNote;

  /// No description provided for @showcaseNoteHint.
  ///
  /// In az, this message translates to:
  /// **'Nə edildi, nə dəyişdirildi?'**
  String get showcaseNoteHint;

  /// No description provided for @sampleFireTitle.
  ///
  /// In az, this message translates to:
  /// **'Tüstü detektorlarını dəyiş'**
  String get sampleFireTitle;

  /// No description provided for @sampleFirePlace.
  ///
  /// In az, this message translates to:
  /// **'Gənclik Mall, 3-cü mərtəbə'**
  String get sampleFirePlace;

  /// No description provided for @sampleCameraTitle.
  ///
  /// In az, this message translates to:
  /// **'Giriş kamerasını quraşdır'**
  String get sampleCameraTitle;

  /// No description provided for @sampleCameraPlace.
  ///
  /// In az, this message translates to:
  /// **'Nizami küçəsi 24, əsas giriş'**
  String get sampleCameraPlace;

  /// No description provided for @sampleServerTitle.
  ///
  /// In az, this message translates to:
  /// **'Server şkafında kabelləri yığ'**
  String get sampleServerTitle;

  /// No description provided for @sampleServerPlace.
  ///
  /// In az, this message translates to:
  /// **'Port Baku, texniki otaq'**
  String get sampleServerPlace;

  /// No description provided for @sampleCheckupTitle.
  ///
  /// In az, this message translates to:
  /// **'Aylıq yanğın sistemi baxışı'**
  String get sampleCheckupTitle;

  /// No description provided for @sampleCheckupPlace.
  ///
  /// In az, this message translates to:
  /// **'Xətai anbarı, açar gözlənilir'**
  String get sampleCheckupPlace;

  /// No description provided for @navUsers.
  ///
  /// In az, this message translates to:
  /// **'İşçilər'**
  String get navUsers;

  /// No description provided for @back.
  ///
  /// In az, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @signOut.
  ///
  /// In az, this message translates to:
  /// **'Çıxış'**
  String get signOut;

  /// No description provided for @roleDirector.
  ///
  /// In az, this message translates to:
  /// **'Müdir'**
  String get roleDirector;

  /// No description provided for @roleItLead.
  ///
  /// In az, this message translates to:
  /// **'IT Lead'**
  String get roleItLead;

  /// No description provided for @roleTechLead.
  ///
  /// In az, this message translates to:
  /// **'Texniklərin başçısı'**
  String get roleTechLead;

  /// No description provided for @roleIt.
  ///
  /// In az, this message translates to:
  /// **'IT'**
  String get roleIt;

  /// No description provided for @roleTechnician.
  ///
  /// In az, this message translates to:
  /// **'Texnik'**
  String get roleTechnician;

  /// No description provided for @roleSales.
  ///
  /// In az, this message translates to:
  /// **'Satış'**
  String get roleSales;

  /// No description provided for @loginTitle.
  ///
  /// In az, this message translates to:
  /// **'Daxil ol'**
  String get loginTitle;

  /// No description provided for @loginAction.
  ///
  /// In az, this message translates to:
  /// **'Daxil ol'**
  String get loginAction;

  /// No description provided for @loginHelp.
  ///
  /// In az, this message translates to:
  /// **'Hesabı müdir açır. Parolu unutmusansa, müdirə de, yenisini versin.'**
  String get loginHelp;

  /// No description provided for @noAccessTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabın bağlıdır'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In az, this message translates to:
  /// **'Tətbiqə giriş icazən yoxdur. Səhv olduğunu düşünürsənsə, müdirə de.'**
  String get noAccessBody;

  /// No description provided for @fieldEmail.
  ///
  /// In az, this message translates to:
  /// **'E-poçt'**
  String get fieldEmail;

  /// No description provided for @fieldEmailError.
  ///
  /// In az, this message translates to:
  /// **'E-poçtu düzgün yaz, məsələn: ad@logi.az'**
  String get fieldEmailError;

  /// No description provided for @fieldPassword.
  ///
  /// In az, this message translates to:
  /// **'Parol'**
  String get fieldPassword;

  /// No description provided for @fieldPasswordEmpty.
  ///
  /// In az, this message translates to:
  /// **'Parolu yaz'**
  String get fieldPasswordEmpty;

  /// No description provided for @fieldPasswordError.
  ///
  /// In az, this message translates to:
  /// **'Parol ən azı 8 simvol olmalıdır'**
  String get fieldPasswordError;

  /// No description provided for @fieldPasswordHelper.
  ///
  /// In az, this message translates to:
  /// **'Ən azı 8 simvol. Bu parolu işçiyə özün deyirsən.'**
  String get fieldPasswordHelper;

  /// No description provided for @fieldFirstPassword.
  ///
  /// In az, this message translates to:
  /// **'İlk parol'**
  String get fieldFirstPassword;

  /// No description provided for @fieldNewPassword.
  ///
  /// In az, this message translates to:
  /// **'Yeni parol'**
  String get fieldNewPassword;

  /// No description provided for @fieldNewPasswordHelper.
  ///
  /// In az, this message translates to:
  /// **'Dəyişmirsənsə, boş saxla. Dəyişəndə işçi yenidən daxil olmalıdır.'**
  String get fieldNewPasswordHelper;

  /// No description provided for @passwordShow.
  ///
  /// In az, this message translates to:
  /// **'Parolu göstər'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In az, this message translates to:
  /// **'Parolu gizlət'**
  String get passwordHide;

  /// No description provided for @fieldName.
  ///
  /// In az, this message translates to:
  /// **'Ad və soyad'**
  String get fieldName;

  /// No description provided for @fieldNameError.
  ///
  /// In az, this message translates to:
  /// **'Ad 2-80 simvol olmalıdır'**
  String get fieldNameError;

  /// No description provided for @fieldRole.
  ///
  /// In az, this message translates to:
  /// **'Rol'**
  String get fieldRole;

  /// No description provided for @homeGreeting.
  ///
  /// In az, this message translates to:
  /// **'Salam, {name}'**
  String homeGreeting(String name);

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq yoxdur'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyBody.
  ///
  /// In az, this message translates to:
  /// **'Sənə tapşırıq veriləndə burada görünəcək.'**
  String get tasksEmptyBody;

  /// No description provided for @usersTitle.
  ///
  /// In az, this message translates to:
  /// **'İşçilər'**
  String get usersTitle;

  /// No description provided for @userAdd.
  ///
  /// In az, this message translates to:
  /// **'İşçi əlavə et'**
  String get userAdd;

  /// No description provided for @userNewTitle.
  ///
  /// In az, this message translates to:
  /// **'Yeni işçi'**
  String get userNewTitle;

  /// No description provided for @userCreateAction.
  ///
  /// In az, this message translates to:
  /// **'Hesabı aç'**
  String get userCreateAction;

  /// No description provided for @userSaveAction.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxla'**
  String get userSaveAction;

  /// No description provided for @userCreated.
  ///
  /// In az, this message translates to:
  /// **'Hesab açıldı'**
  String get userCreated;

  /// No description provided for @userSaved.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxlanıldı'**
  String get userSaved;

  /// No description provided for @userBlocked.
  ///
  /// In az, this message translates to:
  /// **'Bağlı'**
  String get userBlocked;

  /// No description provided for @userActive.
  ///
  /// In az, this message translates to:
  /// **'Hesab açıqdır'**
  String get userActive;

  /// No description provided for @userActiveHelp.
  ///
  /// In az, this message translates to:
  /// **'Söndürsən, işçi dərhal tətbiqdən çıxarılır.'**
  String get userActiveHelp;

  /// No description provided for @userNotFoundTitle.
  ///
  /// In az, this message translates to:
  /// **'İşçi tapılmadı'**
  String get userNotFoundTitle;

  /// No description provided for @userNotFoundBody.
  ///
  /// In az, this message translates to:
  /// **'Bu hesab siyahıda yoxdur.'**
  String get userNotFoundBody;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In az, this message translates to:
  /// **'E-poçt və ya parol səhvdir.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountBlocked.
  ///
  /// In az, this message translates to:
  /// **'Hesabın bağlıdır. Müdirə de.'**
  String get errorAccountBlocked;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In az, this message translates to:
  /// **'Çox cəhd etdin. Bir neçə dəqiqə gözlə, sonra yenidən yoxla.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorOffline.
  ///
  /// In az, this message translates to:
  /// **'İnternet yoxdur. Bağlantını yoxla və yenidən cəhd et.'**
  String get errorOffline;

  /// No description provided for @errorEmailTaken.
  ///
  /// In az, this message translates to:
  /// **'Bu e-poçtla hesab artıq var.'**
  String get errorEmailTaken;

  /// No description provided for @errorNotAllowed.
  ///
  /// In az, this message translates to:
  /// **'Bunu etməyə icazən yoxdur.'**
  String get errorNotAllowed;

  /// No description provided for @errorInvalidInput.
  ///
  /// In az, this message translates to:
  /// **'Məlumatı yoxla: sahələrdən biri düzgün deyil.'**
  String get errorInvalidInput;

  /// No description provided for @errorNotAvailable.
  ///
  /// In az, this message translates to:
  /// **'Bu əməliyyat serverdə hələ açılmayıb.'**
  String get errorNotAvailable;

  /// No description provided for @errorUnknown.
  ///
  /// In az, this message translates to:
  /// **'Alınmadı. Yenidən cəhd et.'**
  String get errorUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['az'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'az':
      return AppLocalizationsAz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
