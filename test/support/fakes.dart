import 'dart:async';
import 'dart:typed_data';

import 'package:area_ticket/app.dart';
import 'package:area_ticket/core/api/api_client.dart';
import 'package:area_ticket/core/errors/app_failure.dart';
import 'package:area_ticket/core/location/location.dart';
import 'package:area_ticket/core/router/app_router.dart';
import 'package:area_ticket/core/settings/locale_provider.dart';
import 'package:area_ticket/features/auth/data/auth_repository.dart';
import 'package:area_ticket/features/auth/domain/app_user.dart';
import 'package:area_ticket/features/auth/domain/session.dart';
import 'package:area_ticket/features/chats/data/chats_repository.dart';
import 'package:area_ticket/features/chats/domain/chat.dart';
import 'package:area_ticket/features/company/data/company_repository.dart';
import 'package:area_ticket/features/company/domain/company.dart';
import 'package:area_ticket/features/customers/data/customers_repository.dart';
import 'package:area_ticket/features/customers/domain/customer.dart';
import 'package:area_ticket/features/inbox/data/inbox_repository.dart';
import 'package:area_ticket/features/inbox/domain/notice_item.dart';
import 'package:area_ticket/features/tasks/data/tasks_repository.dart';
import 'package:area_ticket/features/tasks/domain/task.dart';
import 'package:area_ticket/features/tasks/domain/task_status.dart';
import 'package:area_ticket/features/users/data/users_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const company = Company(
  id: 'logi',
  name: 'Logi Group',
  code: 'logi',
  active: true,
  roles: [
    CompanyRole(
      id: 'manager',
      name: 'Müdir',
      level: AccessLevel.manager,
      canCreate: true,
    ),
    CompanyRole(
      id: 'lead',
      name: 'Baş texnik',
      level: AccessLevel.lead,
      canCreate: true,
    ),
    CompanyRole(
      id: 'worker',
      name: 'Texnik',
      level: AccessLevel.worker,
      canCreate: false,
    ),
    CompanyRole(
      id: 'sales',
      name: 'Satış',
      level: AccessLevel.sales,
      canCreate: true,
    ),
  ],
  groups: [
    NamedItem(id: 'g1', name: 'Yanğın'),
    NamedItem(id: 'g2', name: 'IT'),
  ],
  jobTypes: [NamedItem(id: 'j1', name: 'Kamera')],
);

AppUser person(
  AccessLevel level, {
  bool active = true,
  String? name,
  String? groupId,
  bool? canCreate,
  DateTime? resetAskedAt,
}) => AppUser(
  uid: 'uid-${level.name}',
  companyId: 'logi',
  name: name ?? 'İşçi ${level.name}',
  username: '${level.name}.logi',
  roleId: level.name,
  level: level,
  groupId: groupId,
  active: active,
  canCreate: canCreate ?? level != AccessLevel.worker,
  resetAskedAt: resetAskedAt,
);

SignedIn signedIn(AccessLevel level, {bool? canCreate, String? groupId}) =>
    SignedIn(person(level, canCreate: canCreate, groupId: groupId), company);

Task task({
  String id = 't1',
  int number = 7,
  TaskStatus status = TaskStatus.fresh,
  List<String> assigneeIds = const ['uid-worker'],
  bool urgent = false,
  DateTime? dueAt,
}) => Task(
  id: id,
  number: number,
  text: 'Kameranı quraşdır $number',
  status: status,
  createdBy: 'uid-manager',
  customerName: 'Nümunə Mall',
  address: 'Nizami küçəsi 24',
  phone: '+994 00 000 00 00',
  assigneeIds: assigneeIds,
  urgent: urgent,
  dueAt: dueAt,
  createdAt: DateTime(2026, 12, 1, 9),
);

class FakeAuth implements AuthRepository {
  FakeAuth([this._session = const SignedOut()]);

  Session _session;
  AppFailure? failure;
  Completer<void>? gate;
  var attempts = 0;
  final _changes = StreamController<Session>.broadcast();

  void emit(Session session) => _changes.add(_session = session);

  @override
  Stream<Session> watchSession() async* {
    yield _session;
    yield* _changes.stream;
  }

  @override
  Stream<bool?> watchAdmin() => Stream.value(true);

  @override
  Future<void> signIn(String username, String password) async {
    attempts++;
    await gate?.future;
    if (failure case final failure?) throw failure;
    emit(signedIn(AccessLevel.manager));
  }

  @override
  Future<void> signOut() async => emit(const SignedOut());
}

class FakeUsers implements UsersRepository {
  FakeUsers(this.users);

  List<AppUser> users;
  AppFailure? failure;
  final calls = <String>[];

  String _rights(UserRights r) =>
      '${r.roleId}/${r.groupId ?? '-'}/${r.createOverride ?? '-'}';

  @override
  Stream<List<AppUser>> watchUsers(String companyId) => Stream.value(users);

  @override
  Future<String> createUser(
    String companyId, {
    required String name,
    required String username,
    required String password,
    required UserRights rights,
  }) async {
    if (failure case final failure?) throw failure;
    calls.add('create $companyId $name $username $password ${_rights(rights)}');
    return '$username.$companyId';
  }

  @override
  Future<void> updateUser(
    String companyId,
    String uid, {
    required String name,
    required UserRights rights,
    required bool active,
  }) async => calls.add('update $uid $name ${_rights(rights)} $active');

  @override
  Future<void> setPassword(
    String companyId,
    String uid,
    String password,
  ) async => calls.add('password $uid $password');

  @override
  Future<void> askPasswordReset(String username) async {
    if (failure case final failure?) throw failure;
    calls.add('ask $username');
  }

  @override
  Future<void> dismissReset(String companyId, String uid) async =>
      calls.add('dismiss $companyId $uid');

  @override
  Stream<List<AppUser>> watchManagerResets() => Stream.value([
    for (final u in users)
      if (u.isManager && u.resetAskedAt != null) u,
  ]);
}

class FakeTasks implements TasksRepository {
  FakeTasks([this.tasks = const []]);

  List<Task> tasks;
  AppFailure? failure;
  final calls = <String>[];
  TaskDraft? draft;

  @override
  Stream<List<Task>> watchTasks(AppUser user, {required bool open}) =>
      Stream.value([
        for (final t in tasks)
          if (t.isOpen == open) t,
      ]);

  @override
  Stream<Task?> watchTask(AppUser user, String id) =>
      Stream.value(tasks.where((t) => t.id == id).firstOrNull);

  @override
  Stream<List<TaskEvent>> watchEvents(AppUser user, String id) => Stream.value([
    TaskEvent(
      type: 'inProgress',
      by: 'uid-worker',
      at: DateTime(2026, 12, 1, 10),
      location: const SitePoint(lat: 40.4, lng: 49.8, accuracy: 12),
    ),
    TaskEvent(type: 'created', by: 'uid-manager', at: DateTime(2026, 12, 1, 9)),
  ]);

  @override
  Stream<List<Task>> watchCustomerTasks(AppUser user, String customerId) =>
      Stream.value(tasks);

  @override
  Future<Uint8List?> photo(AppUser user, String taskId, String photoId) async =>
      null;

  @override
  Future<String> create(TaskDraft draft, List<Uint8List> photos) async {
    if (failure case final failure?) throw failure;
    this.draft = draft;
    calls.add('create');
    return 'new';
  }

  @override
  Future<void> update(String id, TaskDraft draft) async {
    this.draft = draft;
    calls.add('update $id');
  }

  @override
  Future<void> setStatus(
    String id,
    TaskStatus status, {
    String note = '',
    List<Uint8List> photos = const [],
    SitePoint? location,
  }) async {
    if (failure case final failure?) throw failure;
    calls.add(
      [
        id,
        status.name,
        if (note.isNotEmpty) note,
        if (location != null) '@${location.lat}',
      ].join(' '),
    );
  }

  @override
  Future<void> sendBack(String id, String note) async =>
      calls.add('return $id $note');
}

class FakeChats implements ChatsRepository {
  final sent = <String>[];
  final deleted = <String>[];

  /// Söhbət hələ yaranmayıb: qayda oxumağa icazə vermir.
  var missing = false;
  void Function()? _created;
  var messages = [
    Message(
      id: 'm1',
      by: 'uid-worker',
      text: 'Gəldim',
      at: DateTime(2026, 12, 1, 10),
    ),
  ];

  @override
  Stream<ChatSummary?> watchGeneral(String companyId) => Stream.value(null);

  @override
  Stream<List<ChatSummary>> watchDirect(String companyId, String uid) =>
      Stream.multi((c) {
        void emit() => c.add([
          if (!missing)
            const ChatSummary(
              id: 'dm_uid-manager_uid-worker',
              lastText: 'Gəldim',
              lastBy: 'uid-worker',
            ),
        ]);
        _created = emit;
        emit();
      });

  @override
  Stream<List<Message>> watchMessages(String companyId, String chatId) =>
      missing ? Stream.error(AppFailure.notAllowed) : Stream.value(messages);

  @override
  Future<void> send(String chatId, String text, Uint8List? photo) async {
    sent.add('$chatId $text');
    missing = false;
    _created?.call();
  }

  @override
  Future<void> delete(
    String chatId,
    List<String> messageIds, {
    required bool forAll,
  }) async => deleted.add(
    '$chatId ${messageIds.join(',')} ${forAll ? 'hamı' : 'özüm'}',
  );
}

class FakeLocation implements LocationSource {
  AppFailure? failure;

  @override
  Future<SitePoint> current() async {
    if (failure case final failure?) throw failure;
    return const SitePoint(lat: 40.4, lng: 49.8, accuracy: 12);
  }
}

class FakeCustomers implements CustomersRepository {
  final saved = <String>[];

  @override
  Stream<List<Customer>> watch(String companyId) => Stream.value(const [
    Customer(id: 'c1', name: 'Nümunə Mall', phone: '+994 1', address: 'Bakı'),
  ]);

  @override
  Future<String> save({
    String? id,
    required String name,
    required String phone,
    required String address,
    required String note,
  }) async {
    saved.add('${id ?? 'new'} $name');
    return id ?? 'c2';
  }
}

class FakeCompanies implements CompanyRepository {
  final calls = <String>[];

  @override
  Stream<List<Company>> watchAll() => Stream.value(const [company]);

  @override
  Stream<Company?> watch(String id) => Stream.value(company);

  @override
  Stream<Uint8List?> watchLogo(String id) => Stream.value(null);

  @override
  Future<void> save(
    String id, {
    required String name,
    required List<CompanyRole> roles,
    required List<NamedItem> groups,
    required List<NamedItem> jobTypes,
  }) async => calls.add(
    'save $id $name ${[for (final j in jobTypes) j.name].join(',')} '
    '${roles.length}',
  );

  @override
  Future<Uint8List?> logoSource(String id) async => null;

  @override
  Future<void> saveLogo(
    String id,
    Uint8List? logo, {
    Uint8List? source,
  }) async => calls.add('logo ${logo == null ? 'silindi' : 'saxlandı'}');

  @override
  Future<String> create({
    required String name,
    required String code,
    required String managerName,
    required String username,
    required String password,
  }) async {
    calls.add('create $code $username');
    return '$username.$code';
  }

  @override
  Future<void> setActive(String id, {required bool active}) async =>
      calls.add('active $id $active');
}

class FakeInbox implements InboxRepository {
  FakeInbox([this.items = const []]);

  List<NoticeItem> items;
  final read = <String>[];

  @override
  Stream<List<NoticeItem>> watch(String uid) => Stream.value(items);

  @override
  Future<void> markRead(String uid, String id) async => read.add(id);
}

class FakeApi implements ApiClient {
  @override
  Future<Map<String, dynamic>> call(
    String action,
    Map<String, Object?> data,
  ) async => {
    'created': 9,
    'done': 6,
    'late': 1,
    'open': 3,
    'blocked': 1,
    'rows': [
      {
        'name': 'Orxan Hüseynov',
        'done': 6,
        'open': 3,
        'blocked': 1,
        'averageMinutes': 95,
      },
    ],
  };
}

class Fakes {
  Fakes(this.auth, {FakeUsers? users, FakeTasks? tasks, FakeInbox? inbox})
    : users =
          users ?? FakeUsers([for (final l in AccessLevel.values) person(l)]),
      tasks = tasks ?? FakeTasks([task()]),
      inbox = inbox ?? FakeInbox();

  final FakeAuth auth;
  final FakeUsers users;
  final FakeTasks tasks;
  final FakeInbox inbox;
  final chats = FakeChats();
  final customers = FakeCustomers();
  final companies = FakeCompanies();
  final location = FakeLocation();
}

Future<void> pumpApp(
  WidgetTester tester,
  Fakes f, {
  Size size = const Size(412, 915),
  String? location,
  String language = 'az',
  Widget app = const AreaTicketApp(),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(f.auth),
      usersRepositoryProvider.overrideWithValue(f.users),
      tasksRepositoryProvider.overrideWithValue(f.tasks),
      chatsRepositoryProvider.overrideWithValue(f.chats),
      customersRepositoryProvider.overrideWithValue(f.customers),
      companyRepositoryProvider.overrideWithValue(f.companies),
      inboxRepositoryProvider.overrideWithValue(f.inbox),
      locationSourceProvider.overrideWithValue(f.location),
      apiClientProvider.overrideWithValue(FakeApi()),
      initialLanguageProvider.overrideWithValue(language),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: app),
  );
  await tester.pumpAndSettle();
  if (location != null) {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
