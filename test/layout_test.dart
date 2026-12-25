import 'package:area_ticket/features/company/domain/company.dart';
import 'package:area_ticket/features/tasks/domain/task_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

const _pages = [
  '/', '/chats', '/menu', '/inbox', '/tasks/new', '/tasks/t1', //
  '/tasks/t1/edit', '/chat/general', '/customers', '/customers/c1', '/report',
  '/users', '/users/new', '/users/uid-worker', '/company',
];

void main() {
  Fakes fakes() => Fakes(
    FakeAuth(signedIn(AccessLevel.manager)),
    tasks: FakeTasks([
      task(status: TaskStatus.inProgress, urgent: true, dueAt: DateTime(2020)),
    ]),
  );

  for (final (language, size, scale) in const [
    ('az', Size(360, 740), 1.5),
    ('ru', Size(360, 740), 1.3),
    ('en', Size(1280, 900), 1.0),
  ]) {
    testWidgets('$language ${size.width.toInt()} x$scale: daşma yoxdur', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final path in _pages) {
        await pumpApp(
          tester,
          fakes(),
          size: size,
          language: language,
          location: path,
        );
        expect(tester.takeException(), isNull, reason: path);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('düymələr 48dp-dən kiçik deyil və adı var', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final path in ['/', '/menu', '/tasks/t1', '/tasks/new', '/chats']) {
      await pumpApp(tester, fakes(), location: path);
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: path,
      );
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: path,
      );
      await tester.pumpWidget(const SizedBox());
    }
    semantics.dispose();
  });
}
