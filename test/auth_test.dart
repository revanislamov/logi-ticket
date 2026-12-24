import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:logi_ticket/core/errors/app_failure.dart';
import 'package:logi_ticket/core/router/app_router.dart';
import 'package:logi_ticket/features/auth/domain/app_user.dart';
import 'package:logi_ticket/features/auth/domain/session.dart';
import 'package:logi_ticket/features/auth/domain/user_role.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

final _loginButton = find.widgetWithText(FilledButton, 'Daxil ol');

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(field('E-poçt'), 'admin@logi.az');
  await tester.enterText(field('Parol'), 'duzgun-parol');
  await tester.tap(_loginButton);
}

void main() {
  group('səhifə icazələri', () {
    final director = SignedIn(person(UserRole.director));
    final technician = SignedIn(person(UserRole.technician));

    test('girişsiz hər yerdən giriş səhifəsinə', () {
      for (final path in [
        '/',
        '/users',
        '/users/new',
        '/profile',
        '/no-access',
      ]) {
        expect(guard(const SignedOut(), path), '/login');
        expect(guard(null, path), '/splash');
        expect(
          guard(const NoAccess(), path),
          path == '/no-access' ? null : '/no-access',
        );
      }
    });

    test('işçilər bölməsi yalnız müdirə açıqdır', () {
      for (final role in UserRole.values) {
        for (final path in ['/users', '/users/new', '/users/abc']) {
          expect(
            guard(SignedIn(person(role)), path),
            role == UserRole.director ? null : '/',
            reason: '${role.name} $path',
          );
        }
      }
    });

    test('girişdən sonra giriş səhifəsində qalmır', () {
      expect(guard(director, '/login'), '/');
      expect(guard(technician, '/splash'), '/');
      expect(guard(technician, '/profile'), null);
    });
  });

  test('natamam və ya tanınmayan rollu profil qəbul edilmir', () {
    final good = {'name': 'A', 'email': 'a@b.az', 'role': 'it', 'active': true};
    expect(AppUser.fromMap('x', good)?.role, UserRole.it);
    expect(AppUser.fromMap('x', null), isNull);
    expect(AppUser.fromMap('x', {...good, 'role': 'root'}), isNull);
    expect(AppUser.fromMap('x', {...good}..remove('active')), isNull);
  });

  testWidgets('boş forma göndərilmir', (tester) async {
    final auth = FakeAuth();
    await pumpApp(tester, auth: auth);
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Parolu yaz'), findsOneWidget);
    expect(auth.attempts, 0);
  });

  testWidgets('səhv parolda səbəb görünür və yenidən cəhd olur', (
    tester,
  ) async {
    final auth = FakeAuth()..failure = AppFailure.invalidCredentials;
    await pumpApp(tester, auth: auth);
    await _login(tester);
    await tester.pumpAndSettle();
    expect(find.text('E-poçt və ya parol səhvdir.'), findsOneWidget);

    auth.failure = null;
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Tapşırıq yoxdur'), findsOneWidget);
  });

  testWidgets('giriş gedərkən düymə ikinci dəfə işləmir', (tester) async {
    final auth = FakeAuth()..gate = Completer<void>();
    await pumpApp(tester, auth: auth);
    await _login(tester);
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(auth.attempts, 1);
    auth.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('hesab bağlananda işçi dərhal çıxarılır', (tester) async {
    final auth = FakeAuth(SignedIn(person(UserRole.technician)));
    await pumpApp(tester, auth: auth);
    expect(find.text('Tapşırıq yoxdur'), findsOneWidget);
    auth.emit(const NoAccess());
    await tester.pumpAndSettle();
    expect(find.text('Hesabın bağlıdır'), findsOneWidget);
    await tester.tap(find.text('Çıxış'));
    await tester.pumpAndSettle();
    expect(_loginButton, findsOneWidget);
  });

  testWidgets('dar ekran və böyük şriftdə giriş daşmır', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, auth: FakeAuth(), size: const Size(360, 640));
    expect(tester.takeException(), isNull);
  });
}
