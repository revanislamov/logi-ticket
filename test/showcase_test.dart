import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logi_ticket/app.dart';
import 'package:logi_ticket/core/theme/logi_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: LogiTicketApp()));
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(360, 740), Size(412, 915), Size(1280, 900)]) {
    testWidgets('nümunə ekran ${size.width.toInt()} enində daşmadan açılır', (
      tester,
    ) async {
      await _pump(tester, size);
      expect(find.text('Bu gün 4 tapşırığın var'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('böyük şrift ölçüsündə daşma yoxdur', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, const Size(360, 740));
    expect(tester.takeException(), isNull);
  });

  testWidgets('addım düyməsi statusu irəli aparır', (tester) async {
    await _pump(tester, const Size(1280, 1400));
    await tester.tap(find.widgetWithText(FilledButton, 'Ofisdən çıxdım'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Başladım'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Bitdi'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Qaldı'), findsOneWidget);
  });

  testWidgets('düymələr 48dp-dən kiçik deyil, hamısının adı var', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const Size(412, 915));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    for (final e in find.byType(InkWell).evaluate()) {
      final size = e.size!;
      expect(size.height, greaterThanOrEqualTo(48), reason: '$e');
      expect(size.width, greaterThanOrEqualTo(48), reason: '$e');
    }
    semantics.dispose();
  });

  testWidgets('tema düyməsi tünd temaya keçir', (tester) async {
    await _pump(tester, const Size(412, 915));
    await tester.tap(find.byIcon(Icons.contrast));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets(
    'addım düyməsi hər platformada 68dp-dir',
    (tester) async {
      await _pump(tester, const Size(1280, 1400));
      final button = find.widgetWithText(FilledButton, 'Ofisdən çıxdım');
      expect(tester.getSize(button).height, LogiSize.step);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.linux,
    }),
  );
}
