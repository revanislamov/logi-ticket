import 'dart:async';

import 'package:area_ticket/core/api/api_client.dart';
import 'package:area_ticket/core/errors/app_failure.dart';
import 'package:area_ticket/core/router/app_router.dart';
import 'package:area_ticket/features/auth/data/auth_repository.dart';
import 'package:area_ticket/features/auth/domain/app_user.dart';
import 'package:area_ticket/features/auth/domain/session.dart';
import 'package:area_ticket/features/company/domain/company.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

final _loginButton = find.widgetWithText(FilledButton, 'Daxil ol');

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(field('İstifadəçi adı'), 'elvin.logi');
  await tester.enterText(field('Parol'), 'duzgun-parol');
  await tester.tap(_loginButton);
}

void main() {
  group('səhifə icazələri', () {
    test('girişsiz və bağlı hesabla heç bir səhifə açılmır', () {
      for (final path in ['/', '/tasks/a', '/users', '/customers', '/report']) {
        expect(guard(const SignedOut(), path), '/login');
        expect(guard(null, path), '/splash');
        expect(guard(const NoAccess(), path), '/no-access');
      }
    });

    test('hər səviyyə yalnız öz bölməsini açır', () {
      final open = {
        AccessLevel.manager: {'/users', '/company', '/customers', '/report'},
        AccessLevel.lead: {'/customers', '/report'},
        AccessLevel.worker: <String>{},
        AccessLevel.sales: {'/customers'},
      };
      for (final MapEntry(key: level, value: allowed) in open.entries) {
        for (final path in ['/users', '/company', '/customers', '/report']) {
          expect(
            guard(signedIn(level), path),
            allowed.contains(path) ? null : '/',
            reason: '${level.name} $path',
          );
        }
      }
    });

    test('ayrıca icazə verilmiş işçi tapşırıq yarada bilir', () {
      expect(guard(signedIn(AccessLevel.worker), '/tasks/new'), '/');
      expect(
        guard(signedIn(AccessLevel.worker, canCreate: true), '/tasks/new'),
        null,
      );
    });
  });

  test('natamam və ya tanınmayan profil qəbul edilmir', () {
    final good = {
      'companyId': 'c',
      'name': 'A',
      'username': 'a.c',
      'roleId': 'r',
      'level': 'worker',
      'active': true,
    };
    expect(AppUser.fromMap('x', good)?.level, AccessLevel.worker);
    expect(AppUser.fromMap('x', null), isNull);
    expect(AppUser.fromMap('x', {...good, 'level': 'root'}), isNull);
    expect(AppUser.fromMap('x', {...good}..remove('active')), isNull);
  });

  test('giriş adı və server xətaları', () {
    expect(loginEmail(' Elvin.LOGI '), 'elvin.logi@areaticket.invalid');
    expect(failureOf(409, 'taken', 'username'), AppFailure.usernameTaken);
    expect(failureOf(409, 'taken', 'code'), AppFailure.codeTaken);
    expect(failureOf(409, 'step', null), AppFailure.changedMeanwhile);
    expect(failureOf(503, 'not-configured', null), AppFailure.notAvailable);
    expect(failureOf(400, 'invalid', 'photos'), AppFailure.badPhoto);
    expect(failureOf(500, 'internal', null), AppFailure.unknown);
  });

  testWidgets('boş forma göndərilmir', (tester) async {
    final f = Fakes(FakeAuth());
    await pumpApp(tester, f);
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Parolu yaz'), findsOneWidget);
    expect(f.auth.attempts, 0);
  });

  testWidgets('səhv parolda səbəb görünür və yenidən cəhd olur', (
    tester,
  ) async {
    final f = Fakes(FakeAuth()..failure = AppFailure.invalidCredentials);
    await pumpApp(tester, f);
    await _login(tester);
    await tester.pumpAndSettle();
    expect(find.text('İstifadəçi adı və ya parol səhvdir.'), findsOneWidget);
    f.auth.failure = null;
    await tester.tap(_loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Açıq (1)'), findsOneWidget);
  });

  testWidgets('giriş gedərkən düymə ikinci dəfə işləmir', (tester) async {
    final f = Fakes(FakeAuth()..gate = Completer<void>());
    await pumpApp(tester, f);
    await _login(tester);
    await tester.pump();
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(f.auth.attempts, 1);
    f.auth.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('hesab bağlananda və şirkət dayandırılanda dərhal çıxarılır', (
    tester,
  ) async {
    final f = Fakes(FakeAuth(signedIn(AccessLevel.worker)));
    await pumpApp(tester, f);
    f.auth.emit(const NoAccess());
    await tester.pumpAndSettle();
    expect(find.text('Hesabın bağlıdır'), findsOneWidget);
    f.auth.emit(const NoAccess(companyPaused: true));
    await tester.pumpAndSettle();
    expect(find.text('Şirkət dayandırılıb'), findsOneWidget);
    await tester.tap(find.text('Çıxış'));
    await tester.pumpAndSettle();
    expect(_loginButton, findsOneWidget);
  });

  testWidgets('dil dəyişir', (tester) async {
    await pumpApp(tester, Fakes(FakeAuth()));
    await tapVisible(tester, find.text('Русский'));
    expect(find.widgetWithText(FilledButton, 'Войти'), findsOneWidget);
    await tapVisible(tester, find.text('English'));
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('parolu unudan sorğu göndərir, xətada mətn itmir', (
    tester,
  ) async {
    final f = Fakes(FakeAuth())..users.failure = AppFailure.offline;
    await pumpApp(tester, f);
    await tester.enterText(field('İstifadəçi adı'), 'mudir.logi');
    await tapVisible(tester, find.text('Parolu unutdum'));
    expect(find.text('mudir.logi'), findsNWidgets(2));
    await tapVisible(tester, find.text('Sorğu göndər'));
    expect(find.textContaining('İnternet yoxdur'), findsOneWidget);
    expect(f.users.calls, isEmpty);
    f.users.failure = null;
    await tapVisible(tester, find.text('Sorğu göndər'));
    expect(f.users.calls, ['ask mudir.logi']);
    expect(find.text('Sorğu göndərildi'), findsOneWidget);
  });
}
