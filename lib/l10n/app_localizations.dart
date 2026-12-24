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
