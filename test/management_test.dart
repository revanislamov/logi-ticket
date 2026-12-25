import 'package:area_ticket/core/errors/app_failure.dart';
import 'package:area_ticket/features/admin/presentation/admin_app.dart';
import 'package:area_ticket/features/company/domain/company.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  Fakes manager() => Fakes(FakeAuth(signedIn(AccessLevel.manager)));

  testWidgets('menyuda hər rol yalnız öz bölmələrini görür', (tester) async {
    final f = manager();
    await pumpApp(tester, f, location: '/menu');
    for (final (level, seen) in [
      (AccessLevel.manager, 4),
      (AccessLevel.lead, 2),
      (AccessLevel.sales, 1),
      (AccessLevel.worker, 0),
    ]) {
      f.auth.emit(signedIn(level));
      await tester.pumpAndSettle();
      final found = [
        for (final t in [
          'Müştərilər',
          'Aylıq hesabat',
          'İşçilər',
          'Şirkət ayarları',
        ])
          if (find.text(t).evaluate().isNotEmpty) t,
      ];
      expect(found.length, seen, reason: '${level.name}: $found');
    }
  });

  testWidgets('yeni işçi rol, qrup və ayrıca icazə ilə açılır', (tester) async {
    final f = manager();
    await pumpApp(tester, f, location: '/users');
    await tapVisible(tester, find.text('İşçi əlavə et'));
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(f.users.calls, isEmpty);
    await tester.enterText(field('Ad və soyad'), ' Günel Əliyeva ');
    await tester.enterText(field('İstifadəçi adı'), 'Gunel');
    await tester.enterText(field('İlk parol'), 'parol-2026');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'IT'));
    await tapVisible(tester, find.byKey(const ValueKey('canCreate')));
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(f.users.calls, [
      'create logi Günel Əliyeva gunel parol-2026 worker/g2/true',
    ]);
    expect(find.text('Hesab açıldı: gunel.logi'), findsOneWidget);
  });

  testWidgets('tutulmuş adda forma itmir', (tester) async {
    final f = manager()..users.failure = AppFailure.usernameTaken;
    await pumpApp(tester, f, location: '/users/new');
    await tester.enterText(field('Ad və soyad'), 'Günel');
    await tester.enterText(field('İstifadəçi adı'), 'it');
    await tester.enterText(field('İlk parol'), 'parol-2026');
    await tapVisible(tester, find.text('Hesabı aç'));
    expect(find.textContaining('tutulub'), findsOneWidget);
    expect(find.text('Günel'), findsOneWidget);
  });

  testWidgets('hesab bağlanır, parol yalnız yazılanda dəyişir', (tester) async {
    final f = manager();
    await pumpApp(tester, f, location: '/users/uid-worker');
    await tapVisible(tester, find.byKey(const ValueKey('active')));
    await tapVisible(tester, find.text('Yadda saxla'));
    expect(f.users.calls, ['update uid-worker İşçi worker worker/-/- false']);
    f.users.calls.clear();
    await tapVisible(tester, find.text('İşçi worker'));
    await tester.enterText(field('Yeni parol'), 'yeni-parol-1');
    await tapVisible(tester, find.text('Yadda saxla'));
    expect(f.users.calls.last, 'password uid-worker yeni-parol-1');
  });

  testWidgets('rəhbər öz rolunu və hesabını dəyişə bilmir', (tester) async {
    await pumpApp(tester, manager(), location: '/users/uid-manager');
    expect(find.widgetWithText(ChoiceChip, 'Müdir'), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('şirkət iş növü əlavə edir', (tester) async {
    final f = manager();
    await pumpApp(tester, f, location: '/company');
    await tapVisible(tester, find.text('İş növü əlavə et'));
    await tester.enterText(field('Ad'), 'Lift');
    await tapVisible(tester, find.text('Oldu'));
    await tapVisible(tester, find.text('Yadda saxla'));
    expect(f.companies.calls, ['save logi Logi Group Kamera,Lift']);
  });

  testWidgets('hesabat rəqəmləri göstərir', (tester) async {
    await pumpApp(tester, manager(), location: '/report');
    expect(find.text('Orxan Hüseynov'), findsOneWidget);
    expect(find.textContaining('orta 1 s 35 dəq'), findsOneWidget);
  });

  group('admin paneli', () {
    test('yalnız platforma admini daxil olur', () {
      expect(adminGuard(const AsyncData(null), '/'), '/login');
      expect(adminGuard(const AsyncData(false), '/c/logi'), '/no-access');
      expect(adminGuard(const AsyncData(true), '/c/logi'), null);
      expect(adminGuard(const AsyncLoading(), '/'), '/splash');
    });

    testWidgets('şirkət açılır', (tester) async {
      final f = Fakes(FakeAuth());
      await pumpApp(tester, f, app: const AdminApp());
      await tapVisible(tester, find.text('Yeni şirkət'));
      await tester.enterText(field('Şirkətin adı'), 'Lift Servis');
      await tester.enterText(field('Şirkətin kodu'), 'lift');
      await tester.enterText(field('Ad və soyad'), 'Rauf');
      await tester.enterText(field('İstifadəçi adı'), 'rauf');
      await tester.enterText(field('İlk parol'), 'parol-2026');
      await tapVisible(tester, find.text('Şirkəti yarat'));
      expect(f.companies.calls, ['create lift rauf']);
    });

    testWidgets('dayandırmaq təsdiq istəyir', (tester) async {
      final f = Fakes(FakeAuth());
      await pumpApp(tester, f, app: const AdminApp());
      await tapVisible(tester, find.text('Logi Group'));
      await tapVisible(tester, find.text('Şirkəti dayandır'));
      expect(f.companies.calls, isEmpty);
      await tapVisible(tester, find.text('Şirkəti dayandır').last);
      expect(f.companies.calls, ['active logi false']);
    });
  });
}
