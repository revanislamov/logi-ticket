// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get appTitle => 'Area Ticket';

  @override
  String get statusNew => 'Yeni';

  @override
  String get statusOnWay => 'Yolda';

  @override
  String get statusInProgress => 'İşdə';

  @override
  String get statusDone => 'Bitdi';

  @override
  String get statusBlocked => 'Bitmədi';

  @override
  String get actionLeaveOffice => 'Ofisdən çıxdım';

  @override
  String get actionStart => 'Başladım';

  @override
  String get actionFinish => 'Bitdi';

  @override
  String get actionBlock => 'Bitmədi';

  @override
  String get actionResume => 'Davam et';

  @override
  String get actionReturn => 'Geri qaytar';

  @override
  String get navTasks => 'Tapşırıqlar';

  @override
  String get navChat => 'Mesajlar';

  @override
  String get navMenu => 'Menyu';

  @override
  String get back => 'Geri';

  @override
  String get close => 'Bağla';

  @override
  String get cancel => 'İmtina';

  @override
  String get ok => 'Oldu';

  @override
  String get save => 'Yadda saxla';

  @override
  String get saved => 'Yadda saxlanıldı';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Dəyiş';

  @override
  String get search => 'Axtar';

  @override
  String get retry => 'Yenidən yoxla';

  @override
  String get language => 'Dil';

  @override
  String get signOut => 'Çıxış';

  @override
  String get loginTitle => 'Daxil ol';

  @override
  String get loginAction => 'Daxil ol';

  @override
  String get loginHelp => 'Hesabı şirkətinin rəhbəri açır.';

  @override
  String get loginForgot => 'Parolu unutdum';

  @override
  String get forgotTitle => 'Yeni parol istə';

  @override
  String get forgotBody =>
      'İşçinin sorğusu şirkətinin rəhbərinə, rəhbərin sorğusu Area Ticket-ə gedir. Yeni parolu sənə onlar deyəcək.';

  @override
  String get forgotSend => 'Sorğu göndər';

  @override
  String get forgotSent => 'Sorğu göndərildi';

  @override
  String get resetWaiting => 'Parol istəyir';

  @override
  String get resetRequests => 'Parol sorğuları';

  @override
  String get resetHelp =>
      'Yeni parol istəyib. Əvvəl tanıdığın nömrəyə zəng edib özü olduğunu yoxla, sonra aşağıda yeni parol yaz.';

  @override
  String get resetDismiss => 'Sorğunu bağla';

  @override
  String get loginUsernameHint => 'Məsələn: elvin.logi';

  @override
  String get noAccessTitle => 'Hesabın bağlıdır';

  @override
  String get noAccessBody =>
      'Tətbiqə giriş icazən yoxdur. Səhv olduğunu düşünürsənsə, rəhbərinə de.';

  @override
  String get companyPausedTitle => 'Şirkət dayandırılıb';

  @override
  String get companyPausedBody =>
      'Şirkətinin girişi müvəqqəti bağlıdır. Rəhbərinə müraciət et.';

  @override
  String get fieldUsername => 'İstifadəçi adı';

  @override
  String get fieldUsernameHelper =>
      'Kiçik latın hərfləri və rəqəm, məsələn: elvin';

  @override
  String get fieldUsernameError =>
      '2-30 simvol: kiçik latın hərfləri, rəqəm və nöqtə';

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
  String get fieldNameError => '2-80 simvol olmalıdır';

  @override
  String get fieldRequired => 'Bu sahəni doldur';

  @override
  String get fieldRole => 'Rol';

  @override
  String get fieldGroup => 'Qrup';

  @override
  String get fieldNote => 'Qeyd';

  @override
  String get fieldTaskText => 'Tapşırıq';

  @override
  String get fieldTaskHint => 'Nə edilməlidir?';

  @override
  String get fieldAssignees => 'Kim görəcək';

  @override
  String get fieldDue => 'Son vaxt';

  @override
  String get fieldJobType => 'İş növü';

  @override
  String get fieldCustomer => 'Müştəri';

  @override
  String get fieldCustomerName => 'Müştərinin adı';

  @override
  String get fieldPhone => 'Telefon';

  @override
  String get fieldAddress => 'Ünvan';

  @override
  String filterOpen(String count) {
    return 'Açıq ($count)';
  }

  @override
  String filterBlocked(String count) {
    return 'Bitmədi ($count)';
  }

  @override
  String get filterDone => 'Bitmiş';

  @override
  String get tasksEmptyTitle => 'Tapşırıq yoxdur';

  @override
  String get tasksEmptyBody => 'Yeni tapşırıq olanda burada görünəcək.';

  @override
  String get tasksEmptyFilter => 'Bu siyahı boşdur.';

  @override
  String get taskNew => 'Yeni tapşırıq';

  @override
  String get taskEdit => 'Tapşırığı dəyiş';

  @override
  String get taskSend => 'Tapşırığı göndər';

  @override
  String get taskCreated => 'Tapşırıq göndərildi';

  @override
  String get taskUrgent => 'Təcili';

  @override
  String get taskUnassigned => 'Hələ heç kimə verilməyib';

  @override
  String taskWholeGroup(String name) {
    return '$name, bütün qrup';
  }

  @override
  String taskDue(String time) {
    return 'Son vaxt: $time';
  }

  @override
  String taskLate(String time) {
    return 'Gecikir: $time';
  }

  @override
  String get taskHistory => 'Gedişat';

  @override
  String get taskMissingTitle => 'Tapşırıq açılmır';

  @override
  String get taskMissingBody =>
      'Tapşırıq başqasına verilib və ya internet yoxdur.';

  @override
  String assignChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count işçi seçilib',
    );
    return '$_temp0';
  }

  @override
  String get assignNobody =>
      'İşçi seçməsən, tapşırığı rəhbər görəcək və özü təyin edəcək.';

  @override
  String get assignGroup => 'İşçi seçməsən, tapşırığı bütün qrup görəcək.';

  @override
  String get dueChoose => 'Tarix və saat seç';

  @override
  String get dueClear => 'Vaxtı sil';

  @override
  String get customerFromBase => 'Bazadan seç';

  @override
  String get openMap => 'Xəritədə aç';

  @override
  String get callCustomer => 'Zəng et';

  @override
  String get eventCreated => 'Tapşırıq yaradıldı';

  @override
  String get eventUpdated => 'Tapşırıq dəyişdirildi';

  @override
  String get eventReturned => 'Geri qaytarıldı';

  @override
  String get finishTitle => 'Tapşırığı bitir';

  @override
  String get finishNote => 'Qeyd: nə edildi?';

  @override
  String get finishSend => 'Bitir və göndər';

  @override
  String get blockTitle => 'Niyə bitmədi?';

  @override
  String get blockReason => 'Səbəb';

  @override
  String get blockSend => 'Rəhbərə bildir';

  @override
  String get noteRequired => 'Səbəbi yaz';

  @override
  String get returnTitle => 'Nə düzəldilməlidir?';

  @override
  String get returnReason => 'Səbəb';

  @override
  String get photo => 'Şəkil';

  @override
  String get photoCamera => 'Kamera';

  @override
  String get photoGallery => 'Şəkil seç';

  @override
  String get photoOpen => 'Şəkli böyüt';

  @override
  String get photoRemove => 'Şəkli çıxar';

  @override
  String get customersTitle => 'Müştərilər';

  @override
  String get customersEmpty => 'Hələ müştəri yoxdur.';

  @override
  String get customerNew => 'Yeni müştəri';

  @override
  String get customerMissing => 'Müştəri tapılmadı';

  @override
  String get customerTasks => 'Keçmiş işlər';

  @override
  String get chatGeneral => 'Ümumi söhbət';

  @override
  String get chatGeneralHint => 'Şirkətin bütün işçiləri';

  @override
  String get chatHint => 'Mesaj yaz';

  @override
  String get chatSend => 'Göndər';

  @override
  String get chatEmptyTitle => 'Hələ mesaj yoxdur';

  @override
  String get chatEmptyBody => 'İlk mesajı sən yaz.';

  @override
  String get inboxTitle => 'Bildirişlər';

  @override
  String get inboxEmpty => 'Bildiriş yoxdur';

  @override
  String get inboxEmptyBody => 'Tapşırıq və mesaj xəbərləri burada görünəcək.';

  @override
  String get noticeUnread => 'Oxunmayıb';

  @override
  String get noticeAssigned => 'Yeni tapşırıq';

  @override
  String get noticeUpdated => 'Tapşırıq dəyişdi';

  @override
  String get noticeReturned => 'Tapşırıq geri qaytarıldı';

  @override
  String get noticeOnWay => 'İşçi yola çıxdı';

  @override
  String get noticeStarted => 'İş başladı';

  @override
  String get noticeDone => 'Tapşırıq bitdi';

  @override
  String get noticeBlocked => 'Tapşırıq bitmədi';

  @override
  String get noticeMessage => 'Yeni mesaj';

  @override
  String get reportTitle => 'Aylıq hesabat';

  @override
  String get monthPrevious => 'Əvvəlki ay';

  @override
  String get monthNext => 'Növbəti ay';

  @override
  String get reportWorker => 'İşçi';

  @override
  String get reportDone => 'Bitib';

  @override
  String get reportCreated => 'Yaradılıb';

  @override
  String get reportOpen => 'Açıq';

  @override
  String get reportBlocked => 'Bitmədi';

  @override
  String get reportAverage => 'Orta vaxt (dəqiqə)';

  @override
  String get reportOpenNow => 'İndi açıq';

  @override
  String get reportBlockedNow => 'İndi bitməyən';

  @override
  String get reportLate => 'Gec bitib';

  @override
  String reportAverageValue(String time) {
    return 'orta $time';
  }

  @override
  String reportOpenValue(int count) {
    return '$count açıq';
  }

  @override
  String reportBlockedValue(int count) {
    return '$count bitmədi';
  }

  @override
  String get reportCopy => 'Excel üçün kopyala';

  @override
  String get reportCopied => 'Kopyalandı. Excel-də yapışdır.';

  @override
  String minutes(int count) {
    return '$count dəq';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours s $minutes dəq';
  }

  @override
  String get usersTitle => 'İşçilər';

  @override
  String get userAdd => 'İşçi əlavə et';

  @override
  String get userNewTitle => 'Yeni işçi';

  @override
  String get userCreateAction => 'Hesabı aç';

  @override
  String userCreated(String login) {
    return 'Hesab açıldı: $login';
  }

  @override
  String userLogin(String login) {
    return 'Giriş adı: $login';
  }

  @override
  String get userBlocked => 'Bağlı';

  @override
  String get userActive => 'Hesab açıqdır';

  @override
  String get userActiveHelp => 'Söndürsən, işçi dərhal tətbiqdən çıxarılır.';

  @override
  String get userCanCreate => 'Tapşırıq yarada bilər';

  @override
  String get userCanCreateHelp =>
      'Bu işçi üçün rolun icazəsindən fərqli ola bilər.';

  @override
  String get userNotFoundTitle => 'İşçi tapılmadı';

  @override
  String get userNotFoundBody => 'Bu hesab siyahıda yoxdur.';

  @override
  String get companySettings => 'Şirkət ayarları';

  @override
  String get fieldCompanyName => 'Şirkətin adı';

  @override
  String get fieldCompanyCode => 'Şirkətin kodu';

  @override
  String get fieldCodeHelper =>
      '2-16 kiçik latın hərfi və rəqəm. Giriş adının sonunda olur, sonra dəyişmir.';

  @override
  String get fieldCodeError => '2-16 kiçik latın hərfi və ya rəqəm';

  @override
  String companyCodeInfo(String code) {
    return 'Kod: $code. Giriş adları belə bitir: .$code';
  }

  @override
  String get logoChoose => 'Loqo seç';

  @override
  String get logoRemove => 'Loqonu sil';

  @override
  String get jobTypesTitle => 'İş növləri';

  @override
  String get jobTypesHelp => 'Məsələn: kamera quraşdırma, lift təmiri.';

  @override
  String get jobTypeAdd => 'İş növü əlavə et';

  @override
  String get groupsTitle => 'Qruplar';

  @override
  String get groupsHelp => 'Qrup başçısı yalnız öz qrupuna tapşırıq verir.';

  @override
  String get groupAdd => 'Qrup əlavə et';

  @override
  String get rolesTitle => 'Rollar';

  @override
  String get rolesHelp => 'Adı özün yaz, səlahiyyəti siyahıdan seç.';

  @override
  String get roleAdd => 'Rol əlavə et';

  @override
  String get roleDelete => 'Rolu sil';

  @override
  String get roleLevel => 'Səlahiyyət';

  @override
  String get roleCreates => 'tapşırıq yaradır';

  @override
  String get fieldRoleName => 'Rolun adı';

  @override
  String get fieldRoleHint => 'Məsələn: Baş mühəndis';

  @override
  String get fieldItemName => 'Ad';

  @override
  String get levelManager => 'Rəhbər';

  @override
  String get levelManagerHelp =>
      'Hər şeyi görür, işçiləri və ayarları idarə edir.';

  @override
  String get levelLead => 'Qrup başçısı';

  @override
  String get levelLeadHelp => 'Öz qrupunun tapşırıqlarını və hesabatını görür.';

  @override
  String get levelWorker => 'İşçi';

  @override
  String get levelWorkerHelp => 'Ona və qrupuna verilən tapşırıqları görür.';

  @override
  String get levelSales => 'Satış, operator';

  @override
  String get levelSalesHelp => 'Yaratdığı tapşırıqları izləyir.';

  @override
  String get adminTitle => 'Admin paneli';

  @override
  String get adminCompanies => 'Şirkətlər';

  @override
  String get adminNewCompany => 'Yeni şirkət';

  @override
  String get adminNoCompanies => 'Hələ şirkət yoxdur';

  @override
  String get adminNoCompaniesBody => 'İlk şirkəti yuxarıdakı düymə ilə aç.';

  @override
  String get adminFirstManager => 'Şirkətin rəhbəri';

  @override
  String get adminCreate => 'Şirkəti yarat';

  @override
  String get companyPaused => 'Dayandırılıb';

  @override
  String get companyPause => 'Şirkəti dayandır';

  @override
  String get companyResume => 'Şirkəti yenidən aç';

  @override
  String companyPauseAsk(String name) {
    return '$name dayandırılsın?';
  }

  @override
  String get companyPauseHelp =>
      'Bütün işçiləri dərhal girişi itirəcək. Məlumat silinmir, istənilən vaxt yenidən aça bilərsən.';

  @override
  String get errorInvalidCredentials => 'İstifadəçi adı və ya parol səhvdir.';

  @override
  String get errorAccountBlocked => 'Hesabın bağlıdır. Rəhbərinə de.';

  @override
  String get errorTooManyAttempts =>
      'Çox cəhd etdin. Bir neçə dəqiqə gözlə, sonra yenidən yoxla.';

  @override
  String get errorOffline =>
      'İnternet yoxdur. Bağlantını yoxla və yenidən cəhd et.';

  @override
  String get errorUsernameTaken => 'Bu istifadəçi adı tutulub, başqasını yaz.';

  @override
  String get errorCodeTaken => 'Bu kod başqa şirkətdədir.';

  @override
  String get errorLastManager => 'Şirkətdə ən azı bir aktiv rəhbər qalmalıdır.';

  @override
  String get errorInUse =>
      'Bu rol və ya qrup işçilərdə istifadə olunur. Əvvəl işçiləri dəyiş.';

  @override
  String get errorChanged => 'Tapşırıq artıq dəyişib. Son vəziyyətə bax.';

  @override
  String get errorBadPhoto =>
      'Şəkil alınmadı. JPEG və ya PNG seç, icazəni yoxla.';

  @override
  String get errorBadLogo => 'Şəkil açılmadı. JPEG və ya PNG seç.';

  @override
  String get errorNotAllowed => 'Bunu etməyə icazən yoxdur.';

  @override
  String get errorInvalidInput =>
      'Məlumatı yoxla: sahələrdən biri düzgün deyil.';

  @override
  String get errorNotAvailable => 'Server hələ qoşulmayıb.';

  @override
  String get errorCannotOpen => 'Bu cihazda açılmadı.';

  @override
  String get errorUnknown => 'Alınmadı. Yenidən cəhd et.';

  @override
  String get arrivalTitle => 'Əraziyə çatdın?';

  @override
  String get arrivalHelp => 'Şəkil çək və ya olduğun yeri göndər. Biri bəsdir.';

  @override
  String get arrivalLocate => 'Yerimi göndər';

  @override
  String get arrivalLocating => 'Yer axtarılır…';

  @override
  String arrivalLocated(int meters) {
    return 'Yer götürüldü, ±$meters m';
  }

  @override
  String get arrivalRequired => 'Başlamaq üçün şəkil və ya yer əlavə et.';

  @override
  String eventLocation(int meters) {
    return 'Yerə bax (±$meters m)';
  }

  @override
  String get messageCopy => 'Kopyala';

  @override
  String get messageCopied => 'Kopyalandı';

  @override
  String get messageDeleted => 'Mesaj silindi';

  @override
  String get errorLocationDenied =>
      'Yer icazəsi verilməyib. Ayarlardan icazə ver və ya şəkil çək.';

  @override
  String get errorLocationOff =>
      'Yer tapılmadı. Telefonda yeri (GPS) aç və ya şəkil çək.';

  @override
  String messagesSelected(int count) {
    return '$count seçildi';
  }

  @override
  String messageDeleteAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesaj silinsin?',
      one: 'Mesaj silinsin?',
    );
    return '$_temp0';
  }

  @override
  String get messageDeleteAll => 'Hamıdan sil';

  @override
  String get messageDeleteMine => 'Məndən sil';

  @override
  String get messageGone => 'Bu mesaj silindi';

  @override
  String get messageGoneMine => 'Bu mesajı sildin';

  @override
  String messageGoneBy(String name) {
    return '$name bu mesajı sildi';
  }

  @override
  String get logoAdjust => 'Yerini düzəlt';

  @override
  String get logoEditTitle => 'Loqonu yerləşdir';

  @override
  String get logoEditHelp =>
      'Loqonu barmaqla və ya siçanla sürüşdür, xətlə böyüt.';

  @override
  String get logoFrame => 'Loqonun çərçivəsi';

  @override
  String get logoZoom => 'Böyütmə';

  @override
  String get logoCenter => 'Ortala';

  @override
  String get logoGround => 'Fon';

  @override
  String get logoGroundLight => 'Ağ';

  @override
  String get logoGroundDark => 'Tünd';

  @override
  String get logoPreview => 'Tətbiqdə belə görünəcək';

  @override
  String get logoRemoveAsk => 'Loqo silinsin?';

  @override
  String get signOutAsk => 'Hesabdan çıxırsan?';

  @override
  String get signOutHelp => 'Yenidən girmək üçün parol lazım olacaq.';

  @override
  String get searchEmpty => 'Heç nə tapılmadı';

  @override
  String get chatTask => 'Tapşırıq söhbəti';
}
