// Emulyatorla uçdan-uca: müdir tapşırıq verir, texnik onu bitirir.
//   scripts/test-e2e.sh
import 'package:area_ticket/app.dart';
import 'package:area_ticket/core/firebase/firebase_bootstrap.dart';
import 'package:area_ticket/core/location/location.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const _password = String.fromEnvironment('TEST_USER_PASSWORD');

class _FixedLocation implements LocationSource {
  const _FixedLocation();

  @override
  Future<SitePoint> current() async =>
      const SitePoint(lat: 40.3777, lng: 49.892, accuracy: 12);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('müdir tapşırıq verir, texnik bitirir', (tester) async {
    final text = 'Sınaq ${DateTime.now().millisecondsSinceEpoch}';

    await bootstrapFirebase();
    // Telefonun icazə pəncərəsi testdən basılmır, ona görə yer sabitdir.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationSourceProvider.overrideWithValue(const _FixedLocation()),
        ],
        child: const AreaTicketApp(),
      ),
    );

    final fields = find.byType(TextFormField);

    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (finder.evaluate().isNotEmpty) return;
      }
      final visible = [
        for (final e in find.byType(Text).evaluate()) (e.widget as Text).data,
      ];
      fail('20 saniyədə görünmədi: $finder\nEkranda: $visible');
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.ensureVisible(finder.first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(finder.first);
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> login(String username, String password) async {
      await waitFor(find.text('Parol'));
      await tester.enterText(fields.at(0), username);
      await tester.enterText(fields.at(1), password);
      await tap(find.widgetWithText(FilledButton, 'Daxil ol'));
    }

    Future<void> logout() async {
      await tap(find.byIcon(Icons.grid_view_outlined));
      await tap(find.text('Çıxış'));
      await tap(find.widgetWithText(FilledButton, 'Çıxış'));
      await waitFor(find.text('Parol'));
    }

    // Əvvəlki sessiya qalıbsa, çıx.
    await waitFor(
      find.byWidgetPredicate(
        (w) => w is Text && (w.data == 'Parol' || w.data == 'Bitmiş'),
      ),
    );
    if (find.text('Parol').evaluate().isEmpty) await logout();

    await login('mudir.logi', 'yanlis-parol');
    await waitFor(find.text('İstifadəçi adı və ya parol səhvdir.'));
    await login('mudir.logi', _password);
    await tap(find.byTooltip('Yeni tapşırıq'));
    await waitFor(find.text('Tapşırığı göndər'));
    await tester.enterText(fields.first, text);
    await tap(find.text('Orxan Hüseynov'));
    await tap(find.text('Tapşırığı göndər'));
    await waitFor(find.text('Tapşırıq göndərildi'));
    await logout();

    await login('texnik.logi', _password);
    await waitFor(find.textContaining('№'));
    await tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(find.text(text));
    await tap(find.text('Ofisdən çıxdım'));
    await tap(find.text('Başladım'));
    await tap(find.text('Yerimi göndər'));
    await waitFor(find.text('Yer götürüldü, ±12 m'));
    await tap(find.widgetWithText(FilledButton, 'Başladım').last);
    await tap(find.widgetWithText(FilledButton, 'Bitdi'));
    await waitFor(find.text('Bitir və göndər'));
    await tester.enterText(fields.last, 'Sınaq qeydi');
    await tap(find.text('Bitir və göndər'));
    await waitFor(find.text('Sınaq qeydi'));
  });
}
