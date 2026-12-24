import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logi_ticket/app.dart';
import 'package:logi_ticket/core/errors/app_failure.dart';
import 'package:logi_ticket/core/router/app_router.dart';
import 'package:logi_ticket/features/auth/data/auth_repository.dart';
import 'package:logi_ticket/features/auth/domain/app_user.dart';
import 'package:logi_ticket/features/auth/domain/session.dart';
import 'package:logi_ticket/features/auth/domain/user_role.dart';
import 'package:logi_ticket/features/users/data/users_repository.dart';
import 'package:material_ui/material_ui.dart';

AppUser person(UserRole role, {bool active = true, String? name}) => AppUser(
  uid: 'uid-${role.name}',
  name: name ?? 'İşçi ${role.name}',
  email: '${role.name.toLowerCase()}@logi.az',
  role: role,
  active: active,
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
  Future<void> signIn(String email, String password) async {
    attempts++;
    await gate?.future;
    if (failure case final failure?) throw failure;
    emit(SignedIn(person(UserRole.director)));
  }

  @override
  Future<void> signOut() async => emit(const SignedOut());
}

class FakeUsers implements UsersRepository {
  FakeUsers([this.users = const []]);

  List<AppUser> users;
  AppFailure? failure;
  final calls = <String>[];

  @override
  Stream<List<AppUser>> watchUsers() => Stream.value(users);

  @override
  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (failure case final failure?) throw failure;
    calls.add('create $name $email $password ${role.name}');
  }

  @override
  Future<void> updateUser(
    String uid, {
    required String name,
    required UserRole role,
    required bool active,
  }) async => calls.add('update $uid $name ${role.name} $active');

  @override
  Future<void> setPassword(String uid, String password) async =>
      calls.add('password $uid $password');
}

Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuth auth,
  FakeUsers? users,
  Size size = const Size(412, 915),
  String? location,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      usersRepositoryProvider.overrideWithValue(users ?? FakeUsers()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const LogiTicketApp(),
    ),
  );
  await tester.pumpAndSettle();
  if (location != null) {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
}

Finder field(String label) => find.widgetWithText(TextFormField, label);
