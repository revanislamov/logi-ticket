// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Area Ticket';

  @override
  String get statusNew => 'New';

  @override
  String get statusOnWay => 'On the way';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusDone => 'Done';

  @override
  String get statusBlocked => 'Not finished';

  @override
  String get actionLeaveOffice => 'I\'m on my way';

  @override
  String get actionStart => 'Start work';

  @override
  String get actionFinish => 'Done';

  @override
  String get actionBlock => 'Not finished';

  @override
  String get actionResume => 'Resume';

  @override
  String get actionReturn => 'Send back';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navChat => 'Messages';

  @override
  String get navMenu => 'Menu';

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get search => 'Search';

  @override
  String get retry => 'Try again';

  @override
  String get language => 'Language';

  @override
  String get signOut => 'Sign out';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginAction => 'Sign in';

  @override
  String get loginHelp => 'Your company manager creates your account.';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get forgotTitle => 'Ask for a new password';

  @override
  String get forgotBody =>
      'An employee\'s request goes to the company manager, a manager\'s request goes to Area Ticket. They will tell you the new password.';

  @override
  String get forgotSend => 'Send request';

  @override
  String get forgotSent => 'Request sent';

  @override
  String get resetWaiting => 'Needs a password';

  @override
  String get resetRequests => 'Password requests';

  @override
  String get resetHelp =>
      'Asked for a new password. First call a number you already know to confirm it is them, then set a new password below.';

  @override
  String get resetDismiss => 'Dismiss request';

  @override
  String get loginUsernameHint => 'For example: elvin.logi';

  @override
  String get noAccessTitle => 'Your account is closed';

  @override
  String get noAccessBody =>
      'You don\'t have access to the app. If this looks wrong, tell your manager.';

  @override
  String get companyPausedTitle => 'This company is paused';

  @override
  String get companyPausedBody =>
      'Your company\'s access is paused for now. Contact your manager.';

  @override
  String get fieldUsername => 'Username';

  @override
  String get fieldUsernameHelper =>
      'Lowercase Latin letters and digits, for example: elvin';

  @override
  String get fieldUsernameError =>
      '2-30 characters: lowercase Latin letters, digits and dots';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldPasswordEmpty => 'Enter your password';

  @override
  String get fieldPasswordError => 'The password needs at least 8 characters';

  @override
  String get fieldPasswordHelper =>
      'At least 8 characters. You give this password to the employee.';

  @override
  String get fieldFirstPassword => 'First password';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get fieldNewPasswordHelper =>
      'Leave empty to keep it. After a change the employee must sign in again.';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get fieldName => 'Full name';

  @override
  String get fieldNameError => 'Must be 2-80 characters';

  @override
  String get fieldRequired => 'Fill in this field';

  @override
  String get fieldRole => 'Role';

  @override
  String get fieldGroup => 'Group';

  @override
  String get fieldNote => 'Note';

  @override
  String get fieldTaskText => 'Task';

  @override
  String get fieldTaskHint => 'What needs to be done?';

  @override
  String get fieldAssignees => 'Assigned to';

  @override
  String get fieldDue => 'Due';

  @override
  String get fieldJobType => 'Job type';

  @override
  String get fieldCustomer => 'Customer';

  @override
  String get fieldCustomerName => 'Customer name';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldAddress => 'Address';

  @override
  String filterOpen(String count) {
    return 'Open ($count)';
  }

  @override
  String filterBlocked(String count) {
    return 'Not finished ($count)';
  }

  @override
  String get filterDone => 'Done';

  @override
  String get tasksEmptyTitle => 'No tasks';

  @override
  String get tasksEmptyBody => 'New tasks will show up here.';

  @override
  String get tasksEmptyFilter => 'This list is empty.';

  @override
  String get taskNew => 'New task';

  @override
  String get taskEdit => 'Edit task';

  @override
  String get taskSend => 'Send task';

  @override
  String get taskCreated => 'Task sent';

  @override
  String get taskUrgent => 'Urgent';

  @override
  String get taskUnassigned => 'Not assigned yet';

  @override
  String taskWholeGroup(String name) {
    return '$name, whole group';
  }

  @override
  String taskDue(String time) {
    return 'Due $time';
  }

  @override
  String taskLate(String time) {
    return 'Overdue: $time';
  }

  @override
  String get taskHistory => 'Activity';

  @override
  String get taskMissingTitle => 'This task isn\'t available';

  @override
  String get taskMissingBody =>
      'It was given to someone else, or you\'re offline.';

  @override
  String assignChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people selected',
      one: '$count person selected',
    );
    return '$_temp0';
  }

  @override
  String get assignNobody =>
      'If you don\'t pick anyone, the manager will see the task and assign it.';

  @override
  String get assignGroup =>
      'If you don\'t pick anyone, the whole group will see the task.';

  @override
  String get dueChoose => 'Choose date and time';

  @override
  String get dueClear => 'Clear due date';

  @override
  String get customerFromBase => 'Choose from customers';

  @override
  String get openMap => 'Open in maps';

  @override
  String get callCustomer => 'Call';

  @override
  String get eventCreated => 'Task created';

  @override
  String get eventUpdated => 'Task edited';

  @override
  String get eventReturned => 'Sent back';

  @override
  String get finishTitle => 'Finish task';

  @override
  String get finishNote => 'Note: what was done?';

  @override
  String get finishSend => 'Finish and send';

  @override
  String get blockTitle => 'Why isn\'t it finished?';

  @override
  String get blockReason => 'Reason';

  @override
  String get blockSend => 'Tell the manager';

  @override
  String get noteRequired => 'Write the reason';

  @override
  String get returnTitle => 'What needs fixing?';

  @override
  String get returnReason => 'Reason';

  @override
  String get photo => 'Photo';

  @override
  String get photoCamera => 'Camera';

  @override
  String get photoGallery => 'Choose photo';

  @override
  String get photoOpen => 'Open photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customersEmpty => 'No customers yet.';

  @override
  String get customerNew => 'New customer';

  @override
  String get customerMissing => 'Customer not found';

  @override
  String get customerTasks => 'Past jobs';

  @override
  String get chatGeneral => 'Everyone';

  @override
  String get chatGeneralHint => 'Everyone in the company';

  @override
  String get chatHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmptyTitle => 'No messages yet';

  @override
  String get chatEmptyBody => 'Write the first one.';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxEmpty => 'No notifications';

  @override
  String get inboxEmptyBody =>
      'Updates about tasks and messages will show up here.';

  @override
  String get noticeUnread => 'Unread';

  @override
  String get noticeAssigned => 'New task';

  @override
  String get noticeUpdated => 'Task changed';

  @override
  String get noticeReturned => 'Task sent back';

  @override
  String get noticeOnWay => 'On the way';

  @override
  String get noticeStarted => 'Work started';

  @override
  String get noticeDone => 'Task done';

  @override
  String get noticeBlocked => 'Task not finished';

  @override
  String get noticeMessage => 'New message';

  @override
  String get reportTitle => 'Monthly report';

  @override
  String get monthPrevious => 'Previous month';

  @override
  String get monthNext => 'Next month';

  @override
  String get reportWorker => 'Employee';

  @override
  String get reportDone => 'Done';

  @override
  String get reportCreated => 'Created';

  @override
  String get reportOpen => 'Open';

  @override
  String get reportBlocked => 'Not finished';

  @override
  String get reportAverage => 'Average time (min)';

  @override
  String get reportOpenNow => 'Open now';

  @override
  String get reportBlockedNow => 'Not finished now';

  @override
  String get reportLate => 'Finished late';

  @override
  String reportAverageValue(String time) {
    return '$time on average';
  }

  @override
  String reportOpenValue(int count) {
    return '$count open';
  }

  @override
  String reportBlockedValue(int count) {
    return '$count not finished';
  }

  @override
  String get reportCopy => 'Copy for Excel';

  @override
  String get reportCopied => 'Copied. Paste it into Excel.';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get usersTitle => 'Employees';

  @override
  String get userAdd => 'Add employee';

  @override
  String get userNewTitle => 'New employee';

  @override
  String get userCreateAction => 'Create account';

  @override
  String userCreated(String login) {
    return 'Account created: $login';
  }

  @override
  String userLogin(String login) {
    return 'Sign-in name: $login';
  }

  @override
  String get userBlocked => 'Closed';

  @override
  String get userActive => 'Account is open';

  @override
  String get userActiveHelp =>
      'Turn it off and the employee loses access right away.';

  @override
  String get userCanCreate => 'Can create tasks';

  @override
  String get userCanCreateHelp => 'Can differ from the role for this person.';

  @override
  String get userNotFoundTitle => 'Employee not found';

  @override
  String get userNotFoundBody => 'This account isn\'t in the list.';

  @override
  String get companySettings => 'Company settings';

  @override
  String get fieldCompanyName => 'Company name';

  @override
  String get fieldCompanyCode => 'Company code';

  @override
  String get fieldCodeHelper =>
      '2-16 lowercase Latin letters and digits. It ends every sign-in name and can\'t be changed later.';

  @override
  String get fieldCodeError => '2-16 lowercase Latin letters or digits';

  @override
  String companyCodeInfo(String code) {
    return 'Code: $code. Sign-in names end with .$code';
  }

  @override
  String get logoChoose => 'Choose logo';

  @override
  String get logoRemove => 'Remove logo';

  @override
  String get jobTypesTitle => 'Job types';

  @override
  String get jobTypesHelp => 'For example: camera installation, lift repair.';

  @override
  String get jobTypeAdd => 'Add job type';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get groupsHelp => 'A group lead gives tasks only to their own group.';

  @override
  String get groupAdd => 'Add group';

  @override
  String get rolesTitle => 'Roles';

  @override
  String get rolesHelp =>
      'Name it yourself and pick the access level from the list.';

  @override
  String get roleAdd => 'Add role';

  @override
  String get roleDelete => 'Delete role';

  @override
  String get roleLevel => 'Access level';

  @override
  String get roleCreates => 'creates tasks';

  @override
  String get fieldRoleName => 'Role name';

  @override
  String get fieldRoleHint => 'For example: Chief engineer';

  @override
  String get fieldItemName => 'Name';

  @override
  String get levelManager => 'Manager';

  @override
  String get levelManagerHelp =>
      'Sees everything, manages employees and settings.';

  @override
  String get levelLead => 'Group lead';

  @override
  String get levelLeadHelp => 'Sees their group\'s tasks and report.';

  @override
  String get levelWorker => 'Worker';

  @override
  String get levelWorkerHelp => 'Sees tasks given to them or their group.';

  @override
  String get levelSales => 'Sales, operator';

  @override
  String get levelSalesHelp => 'Follows the tasks they create.';

  @override
  String get adminTitle => 'Admin panel';

  @override
  String get adminCompanies => 'Companies';

  @override
  String get adminNewCompany => 'New company';

  @override
  String get adminNoCompanies => 'No companies yet';

  @override
  String get adminNoCompaniesBody =>
      'Create the first one with the button above.';

  @override
  String get adminFirstManager => 'Company manager';

  @override
  String get adminCreate => 'Create company';

  @override
  String get companyPaused => 'Paused';

  @override
  String get companyPause => 'Pause company';

  @override
  String get companyResume => 'Resume company';

  @override
  String companyPauseAsk(String name) {
    return 'Pause $name?';
  }

  @override
  String get companyPauseHelp =>
      'All its employees lose access right away. No data is deleted and you can resume at any time.';

  @override
  String get errorInvalidCredentials => 'Wrong username or password.';

  @override
  String get errorAccountBlocked =>
      'Your account is closed. Contact your manager.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get errorOffline =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get errorUsernameTaken => 'This username is taken. Choose another.';

  @override
  String get errorCodeTaken => 'Another company uses this code.';

  @override
  String get errorLastManager =>
      'The company needs at least one active manager.';

  @override
  String get errorInUse =>
      'This role or group is in use. Move its people first.';

  @override
  String get errorChanged =>
      'The task has already changed. Check its current state.';

  @override
  String get errorBadPhoto =>
      'Couldn\'t add the photo. Choose a JPEG or PNG and check permissions.';

  @override
  String get errorBadLogo => 'Could not open the image. Choose a JPEG or PNG.';

  @override
  String get errorNotAllowed => 'You don\'t have permission to do this.';

  @override
  String get errorInvalidInput =>
      'Check the form: one of the fields isn\'t valid.';

  @override
  String get errorNotAvailable => 'The server isn\'t connected yet.';

  @override
  String get errorCannotOpen => 'Couldn\'t open this on your device.';

  @override
  String get errorUnknown => 'That didn\'t work. Try again.';

  @override
  String get arrivalTitle => 'Are you on site?';

  @override
  String get arrivalHelp =>
      'Take a photo or send your current location. One is enough.';

  @override
  String get arrivalLocate => 'Send my location';

  @override
  String get arrivalLocating => 'Finding location…';

  @override
  String arrivalLocated(int meters) {
    return 'Location added, ±$meters m';
  }

  @override
  String get arrivalRequired => 'Add a photo or your location to start.';

  @override
  String eventLocation(int meters) {
    return 'View location (±$meters m)';
  }

  @override
  String get messageCopy => 'Copy';

  @override
  String get messageCopied => 'Copied';

  @override
  String get messageDeleted => 'Message deleted';

  @override
  String get errorLocationDenied =>
      'Location is not allowed. Allow it in settings or take a photo.';

  @override
  String get errorLocationOff =>
      'Location not found. Turn on location (GPS) or take a photo.';

  @override
  String messagesSelected(int count) {
    return '$count selected';
  }

  @override
  String messageDeleteAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count messages?',
      one: 'Delete message?',
    );
    return '$_temp0';
  }

  @override
  String get messageDeleteAll => 'Delete for everyone';

  @override
  String get messageDeleteMine => 'Delete for me';

  @override
  String get messageGone => 'This message was deleted';

  @override
  String get messageGoneMine => 'You deleted this message';

  @override
  String messageGoneBy(String name) {
    return '$name deleted this message';
  }

  @override
  String get logoAdjust => 'Adjust';

  @override
  String get logoEditTitle => 'Place the logo';

  @override
  String get logoEditHelp =>
      'Drag the logo with a finger or mouse, zoom with the slider.';

  @override
  String get logoFrame => 'Logo frame';

  @override
  String get logoZoom => 'Zoom';

  @override
  String get logoCenter => 'Center';

  @override
  String get logoGround => 'Background';

  @override
  String get logoGroundLight => 'White';

  @override
  String get logoGroundDark => 'Dark';

  @override
  String get logoPreview => 'How it looks in the app';

  @override
  String get logoRemoveAsk => 'Remove the logo?';

  @override
  String get signOutAsk => 'Sign out?';

  @override
  String get signOutHelp => 'You will need your password to sign in again.';

  @override
  String get searchEmpty => 'Nothing found';

  @override
  String get chatTask => 'Task chat';
}
