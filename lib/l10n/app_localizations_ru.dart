// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Area Ticket';

  @override
  String get statusNew => 'Новая';

  @override
  String get statusOnWay => 'В пути';

  @override
  String get statusInProgress => 'В работе';

  @override
  String get statusDone => 'Готово';

  @override
  String get statusBlocked => 'Не выполнена';

  @override
  String get actionLeaveOffice => 'Выехал';

  @override
  String get actionStart => 'Начал';

  @override
  String get actionFinish => 'Готово';

  @override
  String get actionBlock => 'Не готово';

  @override
  String get actionResume => 'Продолжить';

  @override
  String get actionReturn => 'Вернуть';

  @override
  String get navTasks => 'Задачи';

  @override
  String get navChat => 'Сообщения';

  @override
  String get navMenu => 'Меню';

  @override
  String get back => 'Назад';

  @override
  String get close => 'Закрыть';

  @override
  String get cancel => 'Отмена';

  @override
  String get ok => 'Готово';

  @override
  String get save => 'Сохранить';

  @override
  String get saved => 'Сохранено';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get search => 'Поиск';

  @override
  String get retry => 'Повторить';

  @override
  String get language => 'Язык';

  @override
  String get signOut => 'Выйти';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginAction => 'Войти';

  @override
  String get loginHelp => 'Аккаунт открывает руководитель вашей компании.';

  @override
  String get loginForgot => 'Забыли пароль?';

  @override
  String get forgotTitle => 'Запросить новый пароль';

  @override
  String get forgotBody =>
      'Запрос сотрудника получит руководитель компании, запрос руководителя — Area Ticket. Новый пароль вам сообщат они.';

  @override
  String get forgotSend => 'Отправить запрос';

  @override
  String get forgotSent => 'Запрос отправлен';

  @override
  String get resetWaiting => 'Просит пароль';

  @override
  String get resetRequests => 'Запросы пароля';

  @override
  String get resetHelp =>
      'Просит новый пароль. Сначала позвоните по известному вам номеру и убедитесь, что это он, затем задайте новый пароль ниже.';

  @override
  String get resetDismiss => 'Закрыть запрос';

  @override
  String get loginUsernameHint => 'Например: elvin.logi';

  @override
  String get noAccessTitle => 'Аккаунт закрыт';

  @override
  String get noAccessBody =>
      'У вас нет доступа к приложению. Если это ошибка, сообщите руководителю.';

  @override
  String get companyPausedTitle => 'Компания приостановлена';

  @override
  String get companyPausedBody =>
      'Доступ компании временно закрыт. Обратитесь к руководителю.';

  @override
  String get fieldUsername => 'Имя пользователя';

  @override
  String get fieldUsernameHelper =>
      'Строчные латинские буквы и цифры, например: elvin';

  @override
  String get fieldUsernameError =>
      '2-30 символов: строчные латинские буквы, цифры и точка';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldPasswordEmpty => 'Введите пароль';

  @override
  String get fieldPasswordError => 'Пароль должен быть не короче 8 символов';

  @override
  String get fieldPasswordHelper =>
      'Не короче 8 символов. Сообщите этот пароль сотруднику.';

  @override
  String get fieldFirstPassword => 'Первый пароль';

  @override
  String get fieldNewPassword => 'Новый пароль';

  @override
  String get fieldNewPasswordHelper =>
      'Оставьте пустым, если не меняете. После смены сотрудник должен войти заново.';

  @override
  String get passwordShow => 'Показать пароль';

  @override
  String get passwordHide => 'Скрыть пароль';

  @override
  String get fieldName => 'Имя и фамилия';

  @override
  String get fieldNameError => 'Должно быть 2-80 символов';

  @override
  String get fieldRequired => 'Заполните это поле';

  @override
  String get fieldRole => 'Роль';

  @override
  String get fieldGroup => 'Группа';

  @override
  String get fieldNote => 'Заметка';

  @override
  String get fieldTaskText => 'Задача';

  @override
  String get fieldTaskHint => 'Что нужно сделать?';

  @override
  String get fieldAssignees => 'Исполнители';

  @override
  String get fieldDue => 'Срок';

  @override
  String get fieldJobType => 'Вид работ';

  @override
  String get fieldCustomer => 'Клиент';

  @override
  String get fieldCustomerName => 'Имя клиента';

  @override
  String get fieldPhone => 'Телефон';

  @override
  String get fieldAddress => 'Адрес';

  @override
  String filterOpen(String count) {
    return 'Открытые ($count)';
  }

  @override
  String filterBlocked(String count) {
    return 'Не выполнены ($count)';
  }

  @override
  String get filterDone => 'Готовые';

  @override
  String get tasksEmptyTitle => 'Задач нет';

  @override
  String get tasksEmptyBody => 'Новые задачи появятся здесь.';

  @override
  String get tasksEmptyFilter => 'Этот список пуст.';

  @override
  String get taskNew => 'Новая задача';

  @override
  String get taskEdit => 'Изменить задачу';

  @override
  String get taskSend => 'Отправить задачу';

  @override
  String get taskCreated => 'Задача отправлена';

  @override
  String get taskUrgent => 'Срочно';

  @override
  String get taskUnassigned => 'Исполнитель не назначен';

  @override
  String taskWholeGroup(String name) {
    return '$name, вся группа';
  }

  @override
  String taskDue(String time) {
    return 'Срок: $time';
  }

  @override
  String taskLate(String time) {
    return 'Просрочено: $time';
  }

  @override
  String get taskHistory => 'Ход работы';

  @override
  String get taskMissingTitle => 'Задача недоступна';

  @override
  String get taskMissingBody => 'Задача передана другому или нет интернета.';

  @override
  String assignChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count сотрудников',
      few: 'Выбрано $count сотрудника',
      one: 'Выбран $count сотрудник',
    );
    return '$_temp0';
  }

  @override
  String get assignNobody =>
      'Если никого не выбрать, задачу увидит руководитель и назначит сам.';

  @override
  String get assignGroup => 'Если никого не выбрать, задачу увидит вся группа.';

  @override
  String get dueChoose => 'Выбрать дату и время';

  @override
  String get dueClear => 'Убрать срок';

  @override
  String get customerFromBase => 'Выбрать из базы';

  @override
  String get openMap => 'Открыть на карте';

  @override
  String get callCustomer => 'Позвонить';

  @override
  String get eventCreated => 'Задача создана';

  @override
  String get eventUpdated => 'Задача изменена';

  @override
  String get eventReturned => 'Возвращена';

  @override
  String get finishTitle => 'Завершить задачу';

  @override
  String get finishNote => 'Заметка: что сделано?';

  @override
  String get finishSend => 'Завершить и отправить';

  @override
  String get blockTitle => 'Почему не выполнено?';

  @override
  String get blockReason => 'Причина';

  @override
  String get blockSend => 'Сообщить руководителю';

  @override
  String get noteRequired => 'Укажите причину';

  @override
  String get returnTitle => 'Что нужно исправить?';

  @override
  String get returnReason => 'Причина';

  @override
  String get photo => 'Фото';

  @override
  String get photoCamera => 'Камера';

  @override
  String get photoGallery => 'Выбрать фото';

  @override
  String get photoOpen => 'Открыть фото';

  @override
  String get photoRemove => 'Убрать фото';

  @override
  String get customersTitle => 'Клиенты';

  @override
  String get customersEmpty => 'Клиентов пока нет.';

  @override
  String get customerNew => 'Новый клиент';

  @override
  String get customerMissing => 'Клиент не найден';

  @override
  String get customerTasks => 'История работ';

  @override
  String get chatGeneral => 'Общий чат';

  @override
  String get chatGeneralHint => 'Все сотрудники компании';

  @override
  String get chatHint => 'Сообщение';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatEmptyTitle => 'Сообщений пока нет';

  @override
  String get chatEmptyBody => 'Напишите первое сообщение.';

  @override
  String get inboxTitle => 'Уведомления';

  @override
  String get inboxEmpty => 'Уведомлений нет';

  @override
  String get inboxEmptyBody => 'Здесь появятся новости о задачах и сообщениях.';

  @override
  String get noticeUnread => 'Не прочитано';

  @override
  String get noticeAssigned => 'Новая задача';

  @override
  String get noticeUpdated => 'Задача изменена';

  @override
  String get noticeReturned => 'Задача возвращена';

  @override
  String get noticeOnWay => 'Сотрудник выехал';

  @override
  String get noticeStarted => 'Работа начата';

  @override
  String get noticeDone => 'Задача выполнена';

  @override
  String get noticeBlocked => 'Задача не выполнена';

  @override
  String get noticeMessage => 'Новое сообщение';

  @override
  String get reportTitle => 'Отчёт за месяц';

  @override
  String get monthPrevious => 'Предыдущий месяц';

  @override
  String get monthNext => 'Следующий месяц';

  @override
  String get reportWorker => 'Сотрудник';

  @override
  String get reportDone => 'Выполнено';

  @override
  String get reportCreated => 'Создано';

  @override
  String get reportOpen => 'Открыто';

  @override
  String get reportBlocked => 'Не выполнено';

  @override
  String get reportAverage => 'Среднее время (мин)';

  @override
  String get reportOpenNow => 'Открыто сейчас';

  @override
  String get reportBlockedNow => 'Не выполнено сейчас';

  @override
  String get reportLate => 'С опозданием';

  @override
  String reportAverageValue(String time) {
    return 'в среднем $time';
  }

  @override
  String reportOpenValue(int count) {
    return '$count открыто';
  }

  @override
  String reportBlockedValue(int count) {
    return '$count не выполнено';
  }

  @override
  String get reportCopy => 'Скопировать для Excel';

  @override
  String get reportCopied => 'Скопировано. Вставьте в Excel.';

  @override
  String minutes(int count) {
    return '$count мин';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String get usersTitle => 'Сотрудники';

  @override
  String get userAdd => 'Добавить сотрудника';

  @override
  String get userNewTitle => 'Новый сотрудник';

  @override
  String get userCreateAction => 'Создать аккаунт';

  @override
  String userCreated(String login) {
    return 'Аккаунт создан: $login';
  }

  @override
  String userLogin(String login) {
    return 'Имя для входа: $login';
  }

  @override
  String get userBlocked => 'Закрыт';

  @override
  String get userActive => 'Аккаунт открыт';

  @override
  String get userActiveHelp =>
      'Если выключить, сотрудник сразу потеряет доступ.';

  @override
  String get userCanCreate => 'Может создавать задачи';

  @override
  String get userCanCreateHelp =>
      'Для этого сотрудника может отличаться от роли.';

  @override
  String get userNotFoundTitle => 'Сотрудник не найден';

  @override
  String get userNotFoundBody => 'Этого аккаунта нет в списке.';

  @override
  String get companySettings => 'Настройки компании';

  @override
  String get fieldCompanyName => 'Название компании';

  @override
  String get fieldCompanyCode => 'Код компании';

  @override
  String get fieldCodeHelper =>
      '2-16 строчных латинских букв и цифр. Стоит в конце имени для входа и не меняется.';

  @override
  String get fieldCodeError => '2-16 строчных латинских букв или цифр';

  @override
  String companyCodeInfo(String code) {
    return 'Код: $code. Так заканчиваются имена для входа: .$code';
  }

  @override
  String get logoChoose => 'Выбрать логотип';

  @override
  String get logoRemove => 'Удалить логотип';

  @override
  String get jobTypesTitle => 'Виды работ';

  @override
  String get jobTypesHelp => 'Например: установка камер, ремонт лифта.';

  @override
  String get jobTypeAdd => 'Добавить вид работ';

  @override
  String get groupsTitle => 'Группы';

  @override
  String get groupsHelp =>
      'Руководитель группы даёт задачи только своей группе.';

  @override
  String get groupAdd => 'Добавить группу';

  @override
  String get rolesTitle => 'Роли';

  @override
  String get rolesHelp =>
      'Название придумайте сами, доступ выберите из списка.';

  @override
  String get roleAdd => 'Добавить роль';

  @override
  String get roleDelete => 'Удалить роль';

  @override
  String get roleLevel => 'Уровень доступа';

  @override
  String get roleCreates => 'создаёт задачи';

  @override
  String get fieldRoleName => 'Название роли';

  @override
  String get fieldRoleHint => 'Например: главный инженер';

  @override
  String get fieldItemName => 'Название';

  @override
  String get levelManager => 'Руководитель';

  @override
  String get levelManagerHelp =>
      'Видит всё, управляет сотрудниками и настройками.';

  @override
  String get levelLead => 'Руководитель группы';

  @override
  String get levelLeadHelp => 'Видит задачи и отчёт своей группы.';

  @override
  String get levelWorker => 'Сотрудник';

  @override
  String get levelWorkerHelp => 'Видит задачи, данные ему и его группе.';

  @override
  String get levelSales => 'Продажи, оператор';

  @override
  String get levelSalesHelp => 'Следит за созданными им задачами.';

  @override
  String get adminTitle => 'Панель администратора';

  @override
  String get adminCompanies => 'Компании';

  @override
  String get adminNewCompany => 'Новая компания';

  @override
  String get adminNoCompanies => 'Компаний пока нет';

  @override
  String get adminNoCompaniesBody => 'Создайте первую кнопкой выше.';

  @override
  String get adminFirstManager => 'Руководитель компании';

  @override
  String get adminCreate => 'Создать компанию';

  @override
  String get companyPaused => 'Приостановлена';

  @override
  String get companyPause => 'Приостановить компанию';

  @override
  String get companyResume => 'Возобновить доступ';

  @override
  String companyPauseAsk(String name) {
    return 'Приостановить $name?';
  }

  @override
  String get companyPauseHelp =>
      'Все сотрудники сразу потеряют доступ. Данные не удаляются, доступ можно вернуть.';

  @override
  String get errorInvalidCredentials => 'Неверное имя пользователя или пароль.';

  @override
  String get errorAccountBlocked =>
      'Аккаунт закрыт. Обратитесь к руководителю.';

  @override
  String get errorTooManyAttempts =>
      'Слишком много попыток. Подождите несколько минут.';

  @override
  String get errorOffline => 'Нет интернета. Проверьте связь и повторите.';

  @override
  String get errorUsernameTaken => 'Это имя пользователя занято.';

  @override
  String get errorCodeTaken => 'Этот код уже занят.';

  @override
  String get errorLastManager =>
      'В компании должен остаться хотя бы один руководитель.';

  @override
  String get errorInUse =>
      'Роль или группа используется. Сначала измените сотрудников.';

  @override
  String get errorChanged => 'Задача уже изменилась. Проверьте её состояние.';

  @override
  String get errorBadPhoto =>
      'Не удалось добавить фото. Выберите JPEG или PNG и проверьте разрешения.';

  @override
  String get errorBadLogo =>
      'Не удалось открыть изображение. Выберите JPEG или PNG.';

  @override
  String get errorNotAllowed => 'У вас нет доступа к этому действию.';

  @override
  String get errorInvalidInput =>
      'Проверьте данные: одно из полей заполнено неверно.';

  @override
  String get errorNotAvailable => 'Сервер ещё не подключён.';

  @override
  String get errorCannotOpen => 'Не удалось открыть на этом устройстве.';

  @override
  String get errorUnknown => 'Не получилось. Попробуйте ещё раз.';

  @override
  String get arrivalTitle => 'Вы на объекте?';

  @override
  String get arrivalHelp =>
      'Сделайте фото или отправьте своё местоположение. Достаточно одного.';

  @override
  String get arrivalLocate => 'Отправить местоположение';

  @override
  String get arrivalLocating => 'Определяем место…';

  @override
  String arrivalLocated(int meters) {
    return 'Место определено, ±$meters м';
  }

  @override
  String get arrivalRequired => 'Чтобы начать, добавьте фото или место.';

  @override
  String eventLocation(int meters) {
    return 'Место на карте (±$meters м)';
  }

  @override
  String get messageCopy => 'Копировать';

  @override
  String get messageCopied => 'Скопировано';

  @override
  String get messageDeleted => 'Сообщение удалено';

  @override
  String get errorLocationDenied =>
      'Нет доступа к местоположению. Разрешите его в настройках или сделайте фото.';

  @override
  String get errorLocationOff =>
      'Место не найдено. Включите геолокацию (GPS) или сделайте фото.';

  @override
  String messagesSelected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String messageDeleteAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить сообщения ($count)?',
      one: 'Удалить сообщение?',
    );
    return '$_temp0';
  }

  @override
  String get messageDeleteAll => 'Удалить у всех';

  @override
  String get messageDeleteMine => 'Удалить у меня';

  @override
  String get messageGone => 'Сообщение удалено';

  @override
  String get messageGoneMine => 'Вы удалили это сообщение';

  @override
  String messageGoneBy(String name) {
    return '$name: сообщение удалено';
  }

  @override
  String get logoAdjust => 'Поправить';

  @override
  String get logoEditTitle => 'Разместите логотип';

  @override
  String get logoEditHelp =>
      'Двигайте логотип пальцем или мышью, увеличивайте ползунком.';

  @override
  String get logoFrame => 'Рамка логотипа';

  @override
  String get logoZoom => 'Масштаб';

  @override
  String get logoCenter => 'По центру';

  @override
  String get logoGround => 'Фон';

  @override
  String get logoGroundLight => 'Белый';

  @override
  String get logoGroundDark => 'Тёмный';

  @override
  String get logoPreview => 'Так будет в приложении';

  @override
  String get logoRemoveAsk => 'Удалить логотип?';

  @override
  String get signOutAsk => 'Выйти из аккаунта?';

  @override
  String get signOutHelp => 'Чтобы войти снова, понадобится пароль.';

  @override
  String get searchEmpty => 'Ничего не найдено';

  @override
  String get chatTask => 'Чат задачи';
}
