import 'package:area_ticket/core/errors/app_failure.dart';
import 'package:area_ticket/features/company/domain/company.dart';
import 'package:area_ticket/features/inbox/domain/notice_item.dart';
import 'package:area_ticket/features/tasks/domain/task_status.dart';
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
    await tapVisible(tester, find.text('Yeni tapşırıq'));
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
}
