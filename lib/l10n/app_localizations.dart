import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_az.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('az'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In az, this message translates to:
  /// **'Area Ticket'**
  String get appTitle;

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
  /// **'Bitmədi'**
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
  /// **'Bitmədi'**
  String get actionBlock;

  /// No description provided for @actionResume.
  ///
  /// In az, this message translates to:
  /// **'Davam et'**
  String get actionResume;

  /// No description provided for @actionReturn.
  ///
  /// In az, this message translates to:
  /// **'Geri qaytar'**
  String get actionReturn;

  /// No description provided for @navTasks.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıqlar'**
  String get navTasks;

  /// No description provided for @navChat.
  ///
  /// In az, this message translates to:
  /// **'Mesajlar'**
  String get navChat;

  /// No description provided for @navMenu.
  ///
  /// In az, this message translates to:
  /// **'Menyu'**
  String get navMenu;

  /// No description provided for @back.
  ///
  /// In az, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @close.
  ///
  /// In az, this message translates to:
  /// **'Bağla'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In az, this message translates to:
  /// **'İmtina'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In az, this message translates to:
  /// **'Oldu'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxla'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxlanıldı'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In az, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In az, this message translates to:
  /// **'Dəyiş'**
  String get edit;

  /// No description provided for @search.
  ///
  /// In az, this message translates to:
  /// **'Axtar'**
  String get search;

  /// No description provided for @retry.
  ///
  /// In az, this message translates to:
  /// **'Yenidən yoxla'**
  String get retry;

  /// No description provided for @language.
  ///
  /// In az, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @signOut.
  ///
  /// In az, this message translates to:
  /// **'Çıxış'**
  String get signOut;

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
  /// **'Hesabı şirkətinin rəhbəri açır.'**
  String get loginHelp;

  /// No description provided for @loginForgot.
  ///
  /// In az, this message translates to:
  /// **'Parolu unutdum'**
  String get loginForgot;

  /// No description provided for @forgotTitle.
  ///
  /// In az, this message translates to:
  /// **'Yeni parol istə'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In az, this message translates to:
  /// **'İşçinin sorğusu şirkətinin rəhbərinə, rəhbərin sorğusu Area Ticket-ə gedir. Yeni parolu sənə onlar deyəcək.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In az, this message translates to:
  /// **'Sorğu göndər'**
  String get forgotSend;

  /// No description provided for @forgotSent.
  ///
  /// In az, this message translates to:
  /// **'Sorğu göndərildi'**
  String get forgotSent;

  /// No description provided for @resetWaiting.
  ///
  /// In az, this message translates to:
  /// **'Parol istəyir'**
  String get resetWaiting;

  /// No description provided for @resetRequests.
  ///
  /// In az, this message translates to:
  /// **'Parol sorğuları'**
  String get resetRequests;

  /// No description provided for @resetHelp.
  ///
  /// In az, this message translates to:
  /// **'Yeni parol istəyib. Əvvəl tanıdığın nömrəyə zəng edib özü olduğunu yoxla, sonra aşağıda yeni parol yaz.'**
  String get resetHelp;

  /// No description provided for @resetDismiss.
  ///
  /// In az, this message translates to:
  /// **'Sorğunu bağla'**
  String get resetDismiss;

  /// No description provided for @loginUsernameHint.
  ///
  /// In az, this message translates to:
  /// **'Məsələn: elvin.logi'**
  String get loginUsernameHint;

  /// No description provided for @noAccessTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabın bağlıdır'**
  String get noAccessTitle;

  /// No description provided for @noAccessBody.
  ///
  /// In az, this message translates to:
  /// **'Tətbiqə giriş icazən yoxdur. Səhv olduğunu düşünürsənsə, rəhbərinə de.'**
  String get noAccessBody;

  /// No description provided for @companyPausedTitle.
  ///
  /// In az, this message translates to:
  /// **'Şirkət dayandırılıb'**
  String get companyPausedTitle;

  /// No description provided for @companyPausedBody.
  ///
  /// In az, this message translates to:
  /// **'Şirkətinin girişi müvəqqəti bağlıdır. Rəhbərinə müraciət et.'**
  String get companyPausedBody;

  /// No description provided for @fieldUsername.
  ///
  /// In az, this message translates to:
  /// **'İstifadəçi adı'**
  String get fieldUsername;

  /// No description provided for @fieldUsernameHelper.
  ///
  /// In az, this message translates to:
  /// **'Kiçik latın hərfləri və rəqəm, məsələn: elvin'**
  String get fieldUsernameHelper;

  /// No description provided for @fieldUsernameError.
  ///
  /// In az, this message translates to:
  /// **'2-30 simvol: kiçik latın hərfləri, rəqəm və nöqtə'**
  String get fieldUsernameError;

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
  /// **'2-80 simvol olmalıdır'**
  String get fieldNameError;

  /// No description provided for @fieldRequired.
  ///
  /// In az, this message translates to:
  /// **'Bu sahəni doldur'**
  String get fieldRequired;

  /// No description provided for @fieldRole.
  ///
  /// In az, this message translates to:
  /// **'Rol'**
  String get fieldRole;

  /// No description provided for @fieldGroup.
  ///
  /// In az, this message translates to:
  /// **'Qrup'**
  String get fieldGroup;

  /// No description provided for @fieldNote.
  ///
  /// In az, this message translates to:
  /// **'Qeyd'**
  String get fieldNote;

  /// No description provided for @fieldTaskText.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq'**
  String get fieldTaskText;

  /// No description provided for @fieldTaskHint.
  ///
  /// In az, this message translates to:
  /// **'Nə edilməlidir?'**
  String get fieldTaskHint;

  /// No description provided for @fieldAssignees.
  ///
  /// In az, this message translates to:
  /// **'Kim görəcək'**
  String get fieldAssignees;

  /// No description provided for @fieldDue.
  ///
  /// In az, this message translates to:
  /// **'Son vaxt'**
  String get fieldDue;

  /// No description provided for @fieldJobType.
  ///
  /// In az, this message translates to:
  /// **'İş növü'**
  String get fieldJobType;

  /// No description provided for @fieldCustomer.
  ///
  /// In az, this message translates to:
  /// **'Müştəri'**
  String get fieldCustomer;

  /// No description provided for @fieldCustomerName.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin adı'**
  String get fieldCustomerName;

  /// No description provided for @fieldPhone.
  ///
  /// In az, this message translates to:
  /// **'Telefon'**
  String get fieldPhone;

  /// No description provided for @fieldAddress.
  ///
  /// In az, this message translates to:
  /// **'Ünvan'**
  String get fieldAddress;

  /// No description provided for @filterOpen.
  ///
  /// In az, this message translates to:
  /// **'Açıq ({count})'**
  String filterOpen(String count);

  /// No description provided for @filterBlocked.
  ///
  /// In az, this message translates to:
  /// **'Bitmədi ({count})'**
  String filterBlocked(String count);

  /// No description provided for @filterDone.
  ///
  /// In az, this message translates to:
  /// **'Bitmiş'**
  String get filterDone;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq yoxdur'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyBody.
  ///
  /// In az, this message translates to:
  /// **'Yeni tapşırıq olanda burada görünəcək.'**
  String get tasksEmptyBody;

  /// No description provided for @tasksEmptyFilter.
  ///
  /// In az, this message translates to:
  /// **'Bu siyahı boşdur.'**
  String get tasksEmptyFilter;

  /// No description provided for @taskNew.
  ///
  /// In az, this message translates to:
  /// **'Yeni tapşırıq'**
  String get taskNew;

  /// No description provided for @taskEdit.
  ///
  /// In az, this message translates to:
  /// **'Tapşırığı dəyiş'**
  String get taskEdit;

  /// No description provided for @taskSend.
  ///
  /// In az, this message translates to:
  /// **'Tapşırığı göndər'**
  String get taskSend;

  /// No description provided for @taskCreated.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq göndərildi'**
  String get taskCreated;

  /// No description provided for @taskUrgent.
  ///
  /// In az, this message translates to:
  /// **'Təcili'**
  String get taskUrgent;

  /// No description provided for @taskUnassigned.
  ///
  /// In az, this message translates to:
  /// **'Hələ heç kimə verilməyib'**
  String get taskUnassigned;

  /// No description provided for @taskWholeGroup.
  ///
  /// In az, this message translates to:
  /// **'{name}, bütün qrup'**
  String taskWholeGroup(String name);

  /// No description provided for @taskDue.
  ///
  /// In az, this message translates to:
  /// **'Son vaxt: {time}'**
  String taskDue(String time);

  /// No description provided for @taskLate.
  ///
  /// In az, this message translates to:
  /// **'Gecikir: {time}'**
  String taskLate(String time);

  /// No description provided for @taskHistory.
  ///
  /// In az, this message translates to:
  /// **'Gedişat'**
  String get taskHistory;

  /// No description provided for @taskMissingTitle.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq açılmır'**
  String get taskMissingTitle;

  /// No description provided for @taskMissingBody.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq başqasına verilib və ya internet yoxdur.'**
  String get taskMissingBody;

  /// No description provided for @assignChosen.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} işçi seçilib}}'**
  String assignChosen(int count);

  /// No description provided for @assignNobody.
  ///
  /// In az, this message translates to:
  /// **'İşçi seçməsən, tapşırığı rəhbər görəcək və özü təyin edəcək.'**
  String get assignNobody;

  /// No description provided for @assignGroup.
  ///
  /// In az, this message translates to:
  /// **'İşçi seçməsən, tapşırığı bütün qrup görəcək.'**
  String get assignGroup;

  /// No description provided for @dueChoose.
  ///
  /// In az, this message translates to:
  /// **'Tarix və saat seç'**
  String get dueChoose;

  /// No description provided for @dueClear.
  ///
  /// In az, this message translates to:
  /// **'Vaxtı sil'**
  String get dueClear;

  /// No description provided for @customerFromBase.
  ///
  /// In az, this message translates to:
  /// **'Bazadan seç'**
  String get customerFromBase;

  /// No description provided for @openMap.
  ///
  /// In az, this message translates to:
  /// **'Xəritədə aç'**
  String get openMap;

  /// No description provided for @callCustomer.
  ///
  /// In az, this message translates to:
  /// **'Zəng et'**
  String get callCustomer;

  /// No description provided for @eventCreated.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq yaradıldı'**
  String get eventCreated;

  /// No description provided for @eventUpdated.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq dəyişdirildi'**
  String get eventUpdated;

  /// No description provided for @eventReturned.
  ///
  /// In az, this message translates to:
  /// **'Geri qaytarıldı'**
  String get eventReturned;

  /// No description provided for @finishTitle.
  ///
  /// In az, this message translates to:
  /// **'Tapşırığı bitir'**
  String get finishTitle;

  /// No description provided for @finishNote.
  ///
  /// In az, this message translates to:
  /// **'Qeyd: nə edildi?'**
  String get finishNote;

  /// No description provided for @finishSend.
  ///
  /// In az, this message translates to:
  /// **'Bitir və göndər'**
  String get finishSend;

  /// No description provided for @blockTitle.
  ///
  /// In az, this message translates to:
  /// **'Niyə bitmədi?'**
  String get blockTitle;

  /// No description provided for @blockReason.
  ///
  /// In az, this message translates to:
  /// **'Səbəb'**
  String get blockReason;

  /// No description provided for @blockSend.
  ///
  /// In az, this message translates to:
  /// **'Rəhbərə bildir'**
  String get blockSend;

  /// No description provided for @noteRequired.
  ///
  /// In az, this message translates to:
  /// **'Səbəbi yaz'**
  String get noteRequired;

  /// No description provided for @returnTitle.
  ///
  /// In az, this message translates to:
  /// **'Nə düzəldilməlidir?'**
  String get returnTitle;

  /// No description provided for @returnReason.
  ///
  /// In az, this message translates to:
  /// **'Səbəb'**
  String get returnReason;

  /// No description provided for @photo.
  ///
  /// In az, this message translates to:
  /// **'Şəkil'**
  String get photo;

  /// No description provided for @photoCamera.
  ///
  /// In az, this message translates to:
  /// **'Kamera'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In az, this message translates to:
  /// **'Şəkil seç'**
  String get photoGallery;

  /// No description provided for @photoOpen.
  ///
  /// In az, this message translates to:
  /// **'Şəkli böyüt'**
  String get photoOpen;

  /// No description provided for @photoRemove.
  ///
  /// In az, this message translates to:
  /// **'Şəkli çıxar'**
  String get photoRemove;

  /// No description provided for @customersTitle.
  ///
  /// In az, this message translates to:
  /// **'Müştərilər'**
  String get customersTitle;

  /// No description provided for @customersEmpty.
  ///
  /// In az, this message translates to:
  /// **'Hələ müştəri yoxdur.'**
  String get customersEmpty;

  /// No description provided for @customerNew.
  ///
  /// In az, this message translates to:
  /// **'Yeni müştəri'**
  String get customerNew;

  /// No description provided for @customerMissing.
  ///
  /// In az, this message translates to:
  /// **'Müştəri tapılmadı'**
  String get customerMissing;

  /// No description provided for @customerTasks.
  ///
  /// In az, this message translates to:
  /// **'Keçmiş işlər'**
  String get customerTasks;

  /// No description provided for @chatGeneral.
  ///
  /// In az, this message translates to:
  /// **'Ümumi söhbət'**
  String get chatGeneral;

  /// No description provided for @chatGeneralHint.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin bütün işçiləri'**
  String get chatGeneralHint;

  /// No description provided for @chatHint.
  ///
  /// In az, this message translates to:
  /// **'Mesaj yaz'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In az, this message translates to:
  /// **'Göndər'**
  String get chatSend;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In az, this message translates to:
  /// **'Hələ mesaj yoxdur'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyBody.
  ///
  /// In az, this message translates to:
  /// **'İlk mesajı sən yaz.'**
  String get chatEmptyBody;

  /// No description provided for @inboxTitle.
  ///
  /// In az, this message translates to:
  /// **'Bildirişlər'**
  String get inboxTitle;

  /// No description provided for @inboxEmpty.
  ///
  /// In az, this message translates to:
  /// **'Bildiriş yoxdur'**
  String get inboxEmpty;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq və mesaj xəbərləri burada görünəcək.'**
  String get inboxEmptyBody;

  /// No description provided for @noticeUnread.
  ///
  /// In az, this message translates to:
  /// **'Oxunmayıb'**
  String get noticeUnread;

  /// No description provided for @noticeAssigned.
  ///
  /// In az, this message translates to:
  /// **'Yeni tapşırıq'**
  String get noticeAssigned;

  /// No description provided for @noticeUpdated.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq dəyişdi'**
  String get noticeUpdated;

  /// No description provided for @noticeReturned.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq geri qaytarıldı'**
  String get noticeReturned;

  /// No description provided for @noticeOnWay.
  ///
  /// In az, this message translates to:
  /// **'İşçi yola çıxdı'**
  String get noticeOnWay;

  /// No description provided for @noticeStarted.
  ///
  /// In az, this message translates to:
  /// **'İş başladı'**
  String get noticeStarted;

  /// No description provided for @noticeDone.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq bitdi'**
  String get noticeDone;

  /// No description provided for @noticeBlocked.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq bitmədi'**
  String get noticeBlocked;

  /// No description provided for @noticeMessage.
  ///
  /// In az, this message translates to:
  /// **'Yeni mesaj'**
  String get noticeMessage;

  /// No description provided for @reportTitle.
  ///
  /// In az, this message translates to:
  /// **'Aylıq hesabat'**
  String get reportTitle;

  /// No description provided for @monthPrevious.
  ///
  /// In az, this message translates to:
  /// **'Əvvəlki ay'**
  String get monthPrevious;

  /// No description provided for @monthNext.
  ///
  /// In az, this message translates to:
  /// **'Növbəti ay'**
  String get monthNext;

  /// No description provided for @reportWorker.
  ///
  /// In az, this message translates to:
  /// **'İşçi'**
  String get reportWorker;

  /// No description provided for @reportDone.
  ///
  /// In az, this message translates to:
  /// **'Bitib'**
  String get reportDone;

  /// No description provided for @reportCreated.
  ///
  /// In az, this message translates to:
  /// **'Yaradılıb'**
  String get reportCreated;

  /// No description provided for @reportOpen.
  ///
  /// In az, this message translates to:
  /// **'Açıq'**
  String get reportOpen;

  /// No description provided for @reportBlocked.
  ///
  /// In az, this message translates to:
  /// **'Bitmədi'**
  String get reportBlocked;

  /// No description provided for @reportAverage.
  ///
  /// In az, this message translates to:
  /// **'Orta vaxt (dəqiqə)'**
  String get reportAverage;

  /// No description provided for @reportOpenNow.
  ///
  /// In az, this message translates to:
  /// **'İndi açıq'**
  String get reportOpenNow;

  /// No description provided for @reportBlockedNow.
  ///
  /// In az, this message translates to:
  /// **'İndi bitməyən'**
  String get reportBlockedNow;

  /// No description provided for @reportLate.
  ///
  /// In az, this message translates to:
  /// **'Gec bitib'**
  String get reportLate;

  /// No description provided for @reportAverageValue.
  ///
  /// In az, this message translates to:
  /// **'orta {time}'**
  String reportAverageValue(String time);

  /// No description provided for @reportOpenValue.
  ///
  /// In az, this message translates to:
  /// **'{count} açıq'**
  String reportOpenValue(int count);

  /// No description provided for @reportBlockedValue.
  ///
  /// In az, this message translates to:
  /// **'{count} bitmədi'**
  String reportBlockedValue(int count);

  /// No description provided for @reportCopy.
  ///
  /// In az, this message translates to:
  /// **'Excel üçün kopyala'**
  String get reportCopy;

  /// No description provided for @reportCopied.
  ///
  /// In az, this message translates to:
  /// **'Kopyalandı. Excel-də yapışdır.'**
  String get reportCopied;

  /// No description provided for @minutes.
  ///
  /// In az, this message translates to:
  /// **'{count} dəq'**
  String minutes(int count);

  /// No description provided for @hoursMinutes.
  ///
  /// In az, this message translates to:
  /// **'{hours} s {minutes} dəq'**
  String hoursMinutes(int hours, int minutes);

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

  /// No description provided for @userCreated.
  ///
  /// In az, this message translates to:
  /// **'Hesab açıldı: {login}'**
  String userCreated(String login);

  /// No description provided for @userLogin.
  ///
  /// In az, this message translates to:
  /// **'Giriş adı: {login}'**
  String userLogin(String login);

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

  /// No description provided for @userCanCreate.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq yarada bilər'**
  String get userCanCreate;

  /// No description provided for @userCanCreateHelp.
  ///
  /// In az, this message translates to:
  /// **'Bu işçi üçün rolun icazəsindən fərqli ola bilər.'**
  String get userCanCreateHelp;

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

  /// No description provided for @companySettings.
  ///
  /// In az, this message translates to:
  /// **'Şirkət ayarları'**
  String get companySettings;

  /// No description provided for @fieldCompanyName.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin adı'**
  String get fieldCompanyName;

  /// No description provided for @fieldCompanyCode.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin kodu'**
  String get fieldCompanyCode;

  /// No description provided for @fieldCodeHelper.
  ///
  /// In az, this message translates to:
  /// **'2-16 kiçik latın hərfi və rəqəm. Giriş adının sonunda olur, sonra dəyişmir.'**
  String get fieldCodeHelper;

  /// No description provided for @fieldCodeError.
  ///
  /// In az, this message translates to:
  /// **'2-16 kiçik latın hərfi və ya rəqəm'**
  String get fieldCodeError;

  /// No description provided for @companyCodeInfo.
  ///
  /// In az, this message translates to:
  /// **'Kod: {code}. Giriş adları belə bitir: .{code}'**
  String companyCodeInfo(String code);

  /// No description provided for @logoChoose.
  ///
  /// In az, this message translates to:
  /// **'Loqo seç'**
  String get logoChoose;

  /// No description provided for @logoRemove.
  ///
  /// In az, this message translates to:
  /// **'Loqonu sil'**
  String get logoRemove;

  /// No description provided for @jobTypesTitle.
  ///
  /// In az, this message translates to:
  /// **'İş növləri'**
  String get jobTypesTitle;

  /// No description provided for @jobTypesHelp.
  ///
  /// In az, this message translates to:
  /// **'Məsələn: kamera quraşdırma, lift təmiri.'**
  String get jobTypesHelp;

  /// No description provided for @jobTypeAdd.
  ///
  /// In az, this message translates to:
  /// **'İş növü əlavə et'**
  String get jobTypeAdd;

  /// No description provided for @groupsTitle.
  ///
  /// In az, this message translates to:
  /// **'Qruplar'**
  String get groupsTitle;

  /// No description provided for @groupsHelp.
  ///
  /// In az, this message translates to:
  /// **'Qrup başçısı yalnız öz qrupuna tapşırıq verir.'**
  String get groupsHelp;

  /// No description provided for @groupAdd.
  ///
  /// In az, this message translates to:
  /// **'Qrup əlavə et'**
  String get groupAdd;

  /// No description provided for @rolesTitle.
  ///
  /// In az, this message translates to:
  /// **'Rollar'**
  String get rolesTitle;

  /// No description provided for @rolesHelp.
  ///
  /// In az, this message translates to:
  /// **'Adı özün yaz, səlahiyyəti siyahıdan seç.'**
  String get rolesHelp;

  /// No description provided for @roleAdd.
  ///
  /// In az, this message translates to:
  /// **'Rol əlavə et'**
  String get roleAdd;

  /// No description provided for @roleDelete.
  ///
  /// In az, this message translates to:
  /// **'Rolu sil'**
  String get roleDelete;

  /// No description provided for @roleLevel.
  ///
  /// In az, this message translates to:
  /// **'Səlahiyyət'**
  String get roleLevel;

  /// No description provided for @roleCreates.
  ///
  /// In az, this message translates to:
  /// **'tapşırıq yaradır'**
  String get roleCreates;

  /// No description provided for @fieldRoleName.
  ///
  /// In az, this message translates to:
  /// **'Rolun adı'**
  String get fieldRoleName;

  /// No description provided for @fieldRoleHint.
  ///
  /// In az, this message translates to:
  /// **'Məsələn: Baş mühəndis'**
  String get fieldRoleHint;

  /// No description provided for @fieldItemName.
  ///
  /// In az, this message translates to:
  /// **'Ad'**
  String get fieldItemName;

  /// No description provided for @levelManager.
  ///
  /// In az, this message translates to:
  /// **'Rəhbər'**
  String get levelManager;

  /// No description provided for @levelManagerHelp.
  ///
  /// In az, this message translates to:
  /// **'Hər şeyi görür, işçiləri və ayarları idarə edir.'**
  String get levelManagerHelp;

  /// No description provided for @levelLead.
  ///
  /// In az, this message translates to:
  /// **'Qrup başçısı'**
  String get levelLead;

  /// No description provided for @levelLeadHelp.
  ///
  /// In az, this message translates to:
  /// **'Öz qrupunun tapşırıqlarını və hesabatını görür.'**
  String get levelLeadHelp;

  /// No description provided for @levelWorker.
  ///
  /// In az, this message translates to:
  /// **'İşçi'**
  String get levelWorker;

  /// No description provided for @levelWorkerHelp.
  ///
  /// In az, this message translates to:
  /// **'Ona və qrupuna verilən tapşırıqları görür.'**
  String get levelWorkerHelp;

  /// No description provided for @levelSales.
  ///
  /// In az, this message translates to:
  /// **'Satış, operator'**
  String get levelSales;

  /// No description provided for @levelSalesHelp.
  ///
  /// In az, this message translates to:
  /// **'Yaratdığı tapşırıqları izləyir.'**
  String get levelSalesHelp;

  /// No description provided for @adminTitle.
  ///
  /// In az, this message translates to:
  /// **'Admin paneli'**
  String get adminTitle;

  /// No description provided for @adminCompanies.
  ///
  /// In az, this message translates to:
  /// **'Şirkətlər'**
  String get adminCompanies;

  /// No description provided for @adminNewCompany.
  ///
  /// In az, this message translates to:
  /// **'Yeni şirkət'**
  String get adminNewCompany;

  /// No description provided for @adminNoCompanies.
  ///
  /// In az, this message translates to:
  /// **'Hələ şirkət yoxdur'**
  String get adminNoCompanies;

  /// No description provided for @adminNoCompaniesBody.
  ///
  /// In az, this message translates to:
  /// **'İlk şirkəti yuxarıdakı düymə ilə aç.'**
  String get adminNoCompaniesBody;

  /// No description provided for @adminFirstManager.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin rəhbəri'**
  String get adminFirstManager;

  /// No description provided for @adminCreate.
  ///
  /// In az, this message translates to:
  /// **'Şirkəti yarat'**
  String get adminCreate;

  /// No description provided for @companyPaused.
  ///
  /// In az, this message translates to:
  /// **'Dayandırılıb'**
  String get companyPaused;

  /// No description provided for @companyPause.
  ///
  /// In az, this message translates to:
  /// **'Şirkəti dayandır'**
  String get companyPause;

  /// No description provided for @companyResume.
  ///
  /// In az, this message translates to:
  /// **'Şirkəti yenidən aç'**
  String get companyResume;

  /// No description provided for @companyPauseAsk.
  ///
  /// In az, this message translates to:
  /// **'{name} dayandırılsın?'**
  String companyPauseAsk(String name);

  /// No description provided for @companyPauseHelp.
  ///
  /// In az, this message translates to:
  /// **'Bütün işçiləri dərhal girişi itirəcək. Məlumat silinmir, istənilən vaxt yenidən aça bilərsən.'**
  String get companyPauseHelp;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In az, this message translates to:
  /// **'İstifadəçi adı və ya parol səhvdir.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountBlocked.
  ///
  /// In az, this message translates to:
  /// **'Hesabın bağlıdır. Rəhbərinə de.'**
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

  /// No description provided for @errorUsernameTaken.
  ///
  /// In az, this message translates to:
  /// **'Bu istifadəçi adı tutulub, başqasını yaz.'**
  String get errorUsernameTaken;

  /// No description provided for @errorCodeTaken.
  ///
  /// In az, this message translates to:
  /// **'Bu kod başqa şirkətdədir.'**
  String get errorCodeTaken;

  /// No description provided for @errorLastManager.
  ///
  /// In az, this message translates to:
  /// **'Şirkətdə ən azı bir aktiv rəhbər qalmalıdır.'**
  String get errorLastManager;

  /// No description provided for @errorInUse.
  ///
  /// In az, this message translates to:
  /// **'Bu rol və ya qrup işçilərdə istifadə olunur. Əvvəl işçiləri dəyiş.'**
  String get errorInUse;

  /// No description provided for @errorChanged.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq artıq dəyişib. Son vəziyyətə bax.'**
  String get errorChanged;

  /// No description provided for @errorBadPhoto.
  ///
  /// In az, this message translates to:
  /// **'Şəkil alınmadı. JPEG və ya PNG seç, icazəni yoxla.'**
  String get errorBadPhoto;

  /// No description provided for @errorBadLogo.
  ///
  /// In az, this message translates to:
  /// **'Şəkil açılmadı. JPEG və ya PNG seç.'**
  String get errorBadLogo;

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
  /// **'Server hələ qoşulmayıb.'**
  String get errorNotAvailable;

  /// No description provided for @errorCannotOpen.
  ///
  /// In az, this message translates to:
  /// **'Bu cihazda açılmadı.'**
  String get errorCannotOpen;

  /// No description provided for @errorUnknown.
  ///
  /// In az, this message translates to:
  /// **'Alınmadı. Yenidən cəhd et.'**
  String get errorUnknown;

  /// No description provided for @arrivalTitle.
  ///
  /// In az, this message translates to:
  /// **'Əraziyə çatdın?'**
  String get arrivalTitle;

  /// No description provided for @arrivalHelp.
  ///
  /// In az, this message translates to:
  /// **'Şəkil çək və ya olduğun yeri göndər. Biri bəsdir.'**
  String get arrivalHelp;

  /// No description provided for @arrivalLocate.
  ///
  /// In az, this message translates to:
  /// **'Yerimi göndər'**
  String get arrivalLocate;

  /// No description provided for @arrivalLocating.
  ///
  /// In az, this message translates to:
  /// **'Yer axtarılır…'**
  String get arrivalLocating;

  /// No description provided for @arrivalLocated.
  ///
  /// In az, this message translates to:
  /// **'Yer götürüldü, ±{meters} m'**
  String arrivalLocated(int meters);

  /// No description provided for @arrivalRequired.
  ///
  /// In az, this message translates to:
  /// **'Başlamaq üçün şəkil və ya yer əlavə et.'**
  String get arrivalRequired;

  /// No description provided for @eventLocation.
  ///
  /// In az, this message translates to:
  /// **'Yerə bax (±{meters} m)'**
  String eventLocation(int meters);

  /// No description provided for @messageCopy.
  ///
  /// In az, this message translates to:
  /// **'Kopyala'**
  String get messageCopy;

  /// No description provided for @messageCopied.
  ///
  /// In az, this message translates to:
  /// **'Kopyalandı'**
  String get messageCopied;

  /// No description provided for @messageDeleted.
  ///
  /// In az, this message translates to:
  /// **'Mesaj silindi'**
  String get messageDeleted;

  /// No description provided for @errorLocationDenied.
  ///
  /// In az, this message translates to:
  /// **'Yer icazəsi verilməyib. Ayarlardan icazə ver və ya şəkil çək.'**
  String get errorLocationDenied;

  /// No description provided for @errorLocationOff.
  ///
  /// In az, this message translates to:
  /// **'Yer tapılmadı. Telefonda yeri (GPS) aç və ya şəkil çək.'**
  String get errorLocationOff;

  /// No description provided for @messagesSelected.
  ///
  /// In az, this message translates to:
  /// **'{count} seçildi'**
  String messagesSelected(int count);

  /// No description provided for @messageDeleteAsk.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =1{Mesaj silinsin?} other{{count} mesaj silinsin?}}'**
  String messageDeleteAsk(int count);

  /// No description provided for @messageDeleteAll.
  ///
  /// In az, this message translates to:
  /// **'Hamıdan sil'**
  String get messageDeleteAll;

  /// No description provided for @messageDeleteMine.
  ///
  /// In az, this message translates to:
  /// **'Məndən sil'**
  String get messageDeleteMine;

  /// No description provided for @messageGone.
  ///
  /// In az, this message translates to:
  /// **'Bu mesaj silindi'**
  String get messageGone;

  /// No description provided for @messageGoneMine.
  ///
  /// In az, this message translates to:
  /// **'Bu mesajı sildin'**
  String get messageGoneMine;

  /// No description provided for @messageGoneBy.
  ///
  /// In az, this message translates to:
  /// **'{name} bu mesajı sildi'**
  String messageGoneBy(String name);

  /// No description provided for @logoAdjust.
  ///
  /// In az, this message translates to:
  /// **'Yerini düzəlt'**
  String get logoAdjust;

  /// No description provided for @logoEditTitle.
  ///
  /// In az, this message translates to:
  /// **'Loqonu yerləşdir'**
  String get logoEditTitle;

  /// No description provided for @logoEditHelp.
  ///
  /// In az, this message translates to:
  /// **'Loqonu barmaqla və ya siçanla sürüşdür, xətlə böyüt.'**
  String get logoEditHelp;

  /// No description provided for @logoFrame.
  ///
  /// In az, this message translates to:
  /// **'Loqonun çərçivəsi'**
  String get logoFrame;

  /// No description provided for @logoZoom.
  ///
  /// In az, this message translates to:
  /// **'Böyütmə'**
  String get logoZoom;

  /// No description provided for @logoCenter.
  ///
  /// In az, this message translates to:
  /// **'Ortala'**
  String get logoCenter;

  /// No description provided for @logoGround.
  ///
  /// In az, this message translates to:
  /// **'Fon'**
  String get logoGround;

  /// No description provided for @logoGroundLight.
  ///
  /// In az, this message translates to:
  /// **'Ağ'**
  String get logoGroundLight;

  /// No description provided for @logoGroundDark.
  ///
  /// In az, this message translates to:
  /// **'Tünd'**
  String get logoGroundDark;

  /// No description provided for @logoPreview.
  ///
  /// In az, this message translates to:
  /// **'Tətbiqdə belə görünəcək'**
  String get logoPreview;

  /// No description provided for @logoRemoveAsk.
  ///
  /// In az, this message translates to:
  /// **'Loqo silinsin?'**
  String get logoRemoveAsk;

  /// No description provided for @signOutAsk.
  ///
  /// In az, this message translates to:
  /// **'Hesabdan çıxırsan?'**
  String get signOutAsk;

  /// No description provided for @signOutHelp.
  ///
  /// In az, this message translates to:
  /// **'Yenidən girmək üçün parol lazım olacaq.'**
  String get signOutHelp;

  /// No description provided for @searchEmpty.
  ///
  /// In az, this message translates to:
  /// **'Heç nə tapılmadı'**
  String get searchEmpty;

  /// No description provided for @chatTask.
  ///
  /// In az, this message translates to:
  /// **'Tapşırıq söhbəti'**
  String get chatTask;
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
      <String>['az', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'az':
      return AppLocalizationsAz();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
