import 'package:flutter_test/flutter_test.dart';
import 'package:logi_ticket/core/errors/app_failure.dart';
import 'package:logi_ticket/features/auth/domain/session.dart';
import 'package:logi_ticket/features/auth/domain/user_role.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  final director = person(UserRole.director, name: 'Müdir');
  late FakeAuth auth;
  late FakeUsers users;

  setUp(() {
    auth = FakeAuth(SignedIn(director));
    users = FakeUsers([
      director,
      person(UserRole.technician, name: 'Orxan Hüseynov'),
      person(UserRole.sales, name: 'Nigar Şükürova', active: false),
    ]);
  });

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('müdir menyuda İşçilər görür, başqa rollar görmür', (
    tester,
  ) async {
    await pumpApp(tester, auth: auth, users: users);
    expect(find.bySemanticsLabel('İşçilər'), findsOneWidget);
    for (final role in UserRole.values.where((r) => r != UserRole.director)) {
      auth.emit(SignedIn(person(role)));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('İşçilər'), findsNothing, reason: role.name);
    }
  });

  testWidgets('siyahıda ad, rol və bağlı hesab görünür', (tester) async {
    await pumpApp(tester, auth: auth, users: users, location: '/users');
    expect(find.text('Orxan Hüseynov'), findsOneWidget);
    expect(find.text('Texnik'), findsOneWidget);
    expect(find.text('Bağlı'), findsOneWidget);
  });

  testWidgets('yeni işçi seçilən rolla açılır', (tester) async {
    await pumpApp(tester, auth: auth, users: users, location: '/users');
    await tapVisible(tester, find.text('İşçi əlavə et'));
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(users.calls, isEmpty);
    expect(find.text('Parol ən azı 8 simvol olmalıdır'), findsOneWidget);

    await tester.enterText(field('Ad və soyad'), ' Günel Əliyeva ');
    await tester.enterText(field('E-poçt'), 'gunel@logi.az');
    await tester.enterText(field('İlk parol'), 'parol-2026');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'IT Lead'));
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(users.calls, [
      'create Günel Əliyeva gunel@logi.az parol-2026 itLead',
    ]);
    expect(find.text('Hesab açıldı'), findsOneWidget);
    expect(find.text('İşçi əlavə et'), findsOneWidget);
  });

  testWidgets('tutulmuş e-poçtda forma itmir', (tester) async {
    users.failure = AppFailure.emailTaken;
    await pumpApp(tester, auth: auth, users: users, location: '/users/new');
    await tester.enterText(field('Ad və soyad'), 'Günel');
    await tester.enterText(field('E-poçt'), 'it@logi.az');
    await tester.enterText(field('İlk parol'), 'parol-2026');
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(find.text('Bu e-poçtla hesab artıq var.'), findsOneWidget);
    expect(find.text('Günel'), findsOneWidget);
  });

  testWidgets('hesab bağlanır, parol yalnız yazılanda dəyişir', (tester) async {
    await pumpApp(tester, auth: auth, users: users, location: '/users');
    await tapVisible(tester, find.text('Orxan Hüseynov'));
    await tapVisible(tester, find.byType(Switch));
    await tapVisible(tester, find.text('Yadda saxla'));
    expect(users.calls, [
      'update uid-technician Orxan Hüseynov technician false',
    ]);

    users.calls.clear();
    await tapVisible(tester, find.text('Orxan Hüseynov'));
    await tester.enterText(field('Yeni parol'), 'yeni-parol-1');
    await tapVisible(tester, find.text('Yadda saxla'));
    expect(users.calls.last, 'password uid-technician yeni-parol-1');
  });

  testWidgets('müdir öz rolunu və hesabını dəyişə bilmir', (tester) async {
    await pumpApp(
      tester,
      auth: auth,
      users: users,
      location: '/users/${director.uid}',
    );
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('dar ekran və böyük şriftdə daşma yoxdur', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final path in [
      '/',
      '/users',
      '/users/new',
      '/users/uid-sales',
      '/profile',
    ]) {
      await pumpApp(
        tester,
        auth: auth,
        users: users,
        size: const Size(360, 740),
        location: path,
      );
      expect(tester.takeException(), isNull, reason: path);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
