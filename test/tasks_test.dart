import 'package:area_ticket/core/errors/app_failure.dart';
import 'package:area_ticket/features/chats/domain/chat.dart';
import 'package:area_ticket/features/company/domain/company.dart';
import 'package:area_ticket/features/inbox/domain/notice_item.dart';
import 'package:area_ticket/features/tasks/domain/task_status.dart';
import 'package:area_ticket/features/tasks/presentation/task_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

void main() {
  Fakes as(AccessLevel level, [TaskStatus status = TaskStatus.fresh]) => Fakes(
    FakeAuth(signedIn(level)),
    tasks: FakeTasks([task(status: status)]),
  );

  testWidgets('işçi işi addım-addım aparır', (tester) async {
    var f = as(AccessLevel.worker);
    await pumpApp(tester, f, location: '/tasks/t1');
    await tapVisible(tester, find.text('Ofisdən çıxdım'));
    expect(f.tasks.calls, ['t1 onWay']);

    f = as(AccessLevel.worker, TaskStatus.inProgress);
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, f, location: '/tasks/t1');
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Bitdi'));
    await tester.enterText(field('Qeyd: nə edildi?'), 'Dəyişdim');
    await tapVisible(tester, find.text('Bitir və göndər'));
    expect(f.tasks.calls, ['t1 done Dəyişdim']);
    expect(find.text('Bitir və göndər'), findsNothing);
  });

  testWidgets('başlamaq üçün şəkil və ya yer lazımdır', (tester) async {
    final f = as(AccessLevel.worker, TaskStatus.onWay);
    await pumpApp(tester, f, location: '/tasks/t1');
    final start = find.widgetWithText(FilledButton, 'Başladım');
    await tapVisible(tester, start);
    await tapVisible(tester, start.last);
    expect(find.textContaining('şəkil və ya yer əlavə et'), findsOneWidget);
    expect(f.tasks.calls, isEmpty);

    f.location.failure = AppFailure.locationDenied;
    await tapVisible(tester, find.text('Yerimi göndər'));
    expect(find.textContaining('Yer icazəsi verilməyib'), findsOneWidget);
    f.location.failure = null;
    await tapVisible(tester, find.text('Yerimi göndər'));
    expect(find.text('Yer götürüldü, ±12 m'), findsOneWidget);
    await tapVisible(tester, start.last);
    expect(f.tasks.calls, ['t1 inProgress @40.4']);
    expect(find.text('Əraziyə çatdın?'), findsNothing);
  });

  testWidgets('bitməyən işə qayıdanda təkrar təsdiq istənmir', (tester) async {
    final f = as(AccessLevel.worker, TaskStatus.blocked);
    await pumpApp(tester, f, location: '/tasks/t1');
    await tapVisible(tester, find.text('Davam et'));
    expect(f.tasks.calls, ['t1 inProgress']);
  });

  testWidgets('bitmədi səbəbsiz göndərilmir, xətada mətn itmir', (
    tester,
  ) async {
    final f = as(AccessLevel.worker, TaskStatus.inProgress);
    await pumpApp(tester, f, location: '/tasks/t1');
    await tapVisible(tester, find.widgetWithText(OutlinedButton, 'Bitmədi'));
    await tapVisible(tester, find.text('Rəhbərə bildir'));
    expect(find.text('Səbəbi yaz'), findsOneWidget);
    expect(f.tasks.calls, isEmpty);

    f.tasks.failure = AppFailure.offline;
    await tester.enterText(field('Səbəb'), 'Açar yoxdur');
    await tapVisible(tester, find.text('Rəhbərə bildir'));
    expect(find.textContaining('İnternet yoxdur'), findsOneWidget);
    expect(find.text('Açar yoxdur'), findsOneWidget);
    f.tasks.failure = null;
    await tapVisible(tester, find.text('Rəhbərə bildir'));
    expect(f.tasks.calls, ['t1 blocked Açar yoxdur']);
  });

  testWidgets('işi olmayan satış addım düyməsi görmür', (tester) async {
    await pumpApp(tester, as(AccessLevel.sales), location: '/tasks/t1');
    expect(find.text('Ofisdən çıxdım'), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('rəhbər bitmiş işi səbəblə geri qaytarır', (tester) async {
    final f = as(AccessLevel.manager, TaskStatus.done);
    await pumpApp(tester, f, location: '/tasks/t1');
    await tapVisible(tester, find.text('Geri qaytar'));
    await tester.enterText(field('Səbəb'), 'Səs gəlir');
    await tapVisible(tester, find.text('Geri qaytar').last);
    expect(f.tasks.calls, ['return t1 Səs gəlir']);
  });

  testWidgets('yeni tapşırıq: mətn məcburi, qrup və işçi seçilir', (
    tester,
  ) async {
    final f = Fakes(
      FakeAuth(signedIn(AccessLevel.manager)),
      users: FakeUsers([
        person(AccessLevel.manager),
        person(AccessLevel.worker, name: 'Orxan', groupId: 'g1'),
        person(AccessLevel.lead, name: 'Günel', groupId: 'g2'),
      ]),
    );
    await pumpApp(tester, f);
    await tapVisible(tester, find.byTooltip('Yeni tapşırıq'));
    await tapVisible(tester, find.text('Tapşırığı göndər'));
    expect(find.text('Bu sahəni doldur'), findsOneWidget);

    await tester.enterText(field('Tapşırıq'), 'Lifti yoxla');
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Yanğın'));
    expect(find.widgetWithText(FilterChip, 'Günel'), findsNothing);
    await tapVisible(tester, find.widgetWithText(FilterChip, 'Orxan'));
    await tapVisible(tester, find.text('Bazadan seç'));
    await tapVisible(tester, find.widgetWithText(ListTile, 'Nümunə Mall'));
    await tapVisible(tester, find.text('Tapşırığı göndər'));
    final draft = f.tasks.draft!;
    expect(draft.text, 'Lifti yoxla');
    expect(draft.groupId, 'g1');
    expect(draft.assigneeIds, ['uid-worker']);
    expect((draft.customerId, draft.address), ('c1', 'Bakı'));
    expect(find.text('Tapşırıq göndərildi'), findsOneWidget);
  });

  testWidgets('siyahı: təcili və gecikən yuxarıda, süzgəc işləyir', (
    tester,
  ) async {
    final f = Fakes(
      FakeAuth(signedIn(AccessLevel.manager)),
      tasks: FakeTasks([
        task(id: 'a', number: 1),
        task(id: 'b', number: 2, urgent: true),
        task(id: 'c', number: 3, dueAt: DateTime(2020)),
        task(id: 'd', number: 4, status: TaskStatus.blocked),
        task(id: 'e', number: 5, status: TaskStatus.done),
      ]),
    );
    await pumpApp(tester, f, size: const Size(412, 2600));
    double y(int n) => tester.getTopLeft(find.text('Kameranı quraşdır $n')).dy;
    expect(y(3) < y(2) && y(2) < y(1), isTrue);
    expect(find.text('Kameranı quraşdır 5'), findsNothing);
    await tapVisible(tester, find.text('Bitmədi (1)'));
    expect(find.textContaining('Kameranı'), findsOneWidget);
    await tapVisible(tester, find.text('Bitmiş'));
    expect(find.text('Kameranı quraşdır 5'), findsOneWidget);
  });

  testWidgets('tapşırıq açılanda bildirişi oxunmuş olur', (tester) async {
    final f = Fakes(
      FakeAuth(signedIn(AccessLevel.worker)),
      inbox: FakeInbox(const [
        NoticeItem(
          id: 'task_t1',
          kind: 'assigned',
          text: 'Kamera',
          actorName: 'Müdir',
          unread: 2,
          taskId: 't1',
        ),
      ]),
    );
    await pumpApp(tester, f, location: '/inbox');
    expect(find.text('Müdir: Kamera'), findsOneWidget);
    expect(f.inbox.read, isEmpty);
    await tapVisible(tester, find.text('Müdir: Kamera'));
    expect(f.inbox.read, ['task_t1']);
  });

  testWidgets('yad mesajı hamıdan yalnız rəhbər silir, özündən hər kəs', (
    tester,
  ) async {
    for (final (level, chat, can) in [
      (AccessLevel.worker, 'general', true),
      (AccessLevel.manager, 'general', true),
      (AccessLevel.manager, 'dm_uid-manager_uid-worker', false),
      (AccessLevel.lead, 'general', false),
    ]) {
      final f = as(level);
      await pumpApp(tester, f, location: '/chat/$chat');
      await tester.longPress(find.text('Gəldim'));
      await tester.pumpAndSettle();
      expect(find.text('1 seçildi'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Sil'));
      expect(
        find.text('Hamıdan sil'),
        can ? findsOneWidget : findsNothing,
        reason: '${level.name} $chat',
      );
      expect(f.chats.deleted, isEmpty);
      await tapVisible(tester, find.text(can ? 'Hamıdan sil' : 'Məndən sil'));
      expect(f.chats.deleted, ['$chat m1 ${can ? 'hamı' : 'özüm'}']);
      expect(find.text('1 seçildi'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('bir neçə mesaj seçilir, silinənin izi görünür, gizlədilən yox', (
    tester,
  ) async {
    final f = as(AccessLevel.worker);
    Message message(String id, String text, {String? gone, String? hidden}) =>
        Message(
          id: id,
          by: 'uid-worker',
          text: text,
          deletedBy: gone,
          hiddenFor: [?hidden],
        );
    f.chats.messages = [
      message('m4', 'Dörd'),
      message('m3', 'Üç'),
      message('m2', '', gone: 'uid-worker'),
      message('m1', 'Bir', hidden: 'uid-worker'),
    ];
    await pumpApp(tester, f, location: '/chat/general');
    expect(find.text('Bir'), findsNothing);
    expect(find.text('Bu mesajı sildin'), findsOneWidget);

    // Telefonda adi toxunuş seçmir, basıb saxlamaq lazımdır.
    await tapVisible(tester, find.text('Üç'));
    expect(find.text('1 seçildi'), findsNothing);
    await tester.longPress(find.text('Üç'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Dörd'));
    expect(find.text('2 seçildi'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Sil'));
    expect(find.text('2 mesaj silinsin?'), findsOneWidget);
    await tapVisible(tester, find.text('İmtina'));
    await tapVisible(tester, find.text('Bu mesajı sildin'));
    await tapVisible(tester, find.byTooltip('Sil'));
    expect(find.text('Hamıdan sil'), findsOneWidget);
    await tapVisible(tester, find.text('Məndən sil'));
    expect(f.chats.deleted, ['general m4,m3,m2 özüm']);
    // Tək silinmiş mesaj bir də hamıdan silinmir.
    await tester.longPress(find.text('Bu mesajı sildin'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byTooltip('Sil'));
    expect(find.text('Hamıdan sil'), findsNothing);
  });

  testWidgets('tapşırıq mətni, müştəri və nömrə ilə tapılır', (tester) async {
    final f = as(AccessLevel.manager);
    await pumpApp(tester, f);
    final card = find.byType(TaskCard);
    expect(card, findsOneWidget);
    await tapVisible(tester, find.byTooltip('Axtar'));
    await tester.enterText(find.byType(TextField), '№7');
    await tester.pumpAndSettle();
    expect(card, findsOneWidget);
    await tester.enterText(find.byType(TextField), 'belə iş yoxdur');
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    await tapVisible(tester, find.byTooltip('Bağla'));
    expect(card, findsOneWidget);
  });

  testWidgets('mesaj göndərilir', (tester) async {
    final f = as(AccessLevel.manager);
    await pumpApp(tester, f, location: '/chat/t1');
    expect(find.text('Gəldim'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' Yaxşı ');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    expect(f.chats.sent, ['t1 Yaxşı']);
    expect(find.text(' Yaxşı '), findsNothing);
  });

  testWidgets('mesajı olmayan söhbət boş açılır, ilk mesaj görünür', (
    tester,
  ) async {
    for (final chat in ['t1', 'dm_uid-manager_uid-worker']) {
      final f = as(AccessLevel.manager);
      f.chats.missing = true;
      await pumpApp(tester, f, location: '/chat/$chat');
      expect(find.text('Hələ mesaj yoxdur'), findsOneWidget, reason: chat);
      await tester.enterText(find.byType(TextField), 'Salam');
      await tester.tap(find.byIcon(Icons.arrow_upward));
      await tester.pumpAndSettle();
      expect(f.chats.sent, ['$chat Salam']);
      expect(find.text('Gəldim'), findsOneWidget, reason: chat);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
