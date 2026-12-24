// Real emulyatorla uçdan-uca: müdir hesab açır, işçi girir, hesab bağlanır.
//   scripts/test-e2e.sh
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:logi_ticket/app.dart';
import 'package:logi_ticket/core/firebase/firebase_bootstrap.dart';
import 'package:material_ui/material_ui.dart';

const _adminEmail = String.fromEnvironment('ADMIN_EMAIL');
const _adminPassword = String.fromEnvironment('ADMIN_PASSWORD');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('müdir hesab açır, işçi girir, hesab bağlanır', (tester) async {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final email = 'e2e$stamp@logi.az';
    final name = 'Sınaq $stamp';
    const password = 'Sinaq-2026';

    await bootstrapFirebase();
    await tester.pumpWidget(const ProviderScope(child: LogiTicketApp()));

    Finder input(String label) => find.widgetWithText(TextFormField, label);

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
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> login(String user, String pass) async {
      await waitFor(input('E-poçt'));
      await tester.enterText(input('E-poçt'), user);
      await tester.enterText(input('Parol'), pass);
      await tap(find.widgetWithText(FilledButton, 'Daxil ol'));
    }

    Future<void> logout() async {
      await tap(find.byIcon(Icons.person_outline));
      await tap(find.text('Çıxış'));
      await waitFor(input('E-poçt'));
    }

    Future<void> openWorker() async {
      await tap(find.byIcon(Icons.group_outlined));
      await waitFor(find.text('İşçi əlavə et'));
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(find.text(name));
      await waitFor(find.text('Yadda saxla'));
    }

    // Əvvəlki sessiya qalıbsa, çıx.
    await waitFor(
      find.byWidgetPredicate(
        (w) => w is Text && (w.data == 'Parol' || w.data == 'Tapşırıq yoxdur'),
      ),
    );
    if (find.text('Tapşırıq yoxdur').evaluate().isNotEmpty) await logout();

    await login(_adminEmail, 'yanlis-parol');
    await waitFor(find.text('E-poçt və ya parol səhvdir.'));
    await login(_adminEmail, _adminPassword);
    await waitFor(find.text('Tapşırıq yoxdur'));

    await tap(find.byIcon(Icons.group_outlined));
    await tap(find.text('İşçi əlavə et'));
    await waitFor(input('Ad və soyad'));
    await tester.enterText(input('Ad və soyad'), name);
    await tester.enterText(input('E-poçt'), email);
    await tester.enterText(input('İlk parol'), password);
    await tap(find.widgetWithText(ChoiceChip, 'Texnik'));
    await tap(find.text('Hesabı aç'));
    await waitFor(find.text('Hesab açıldı'));
    await logout();

    await login(email, password);
    await waitFor(find.text('Salam, $name'));
    expect(find.text('Texnik'), findsOneWidget);
    expect(find.byIcon(Icons.group_outlined), findsNothing);
    await logout();

    await login(_adminEmail, _adminPassword);
    await openWorker();
    await tap(find.byType(Switch));
    await tap(find.text('Yadda saxla'));
    await waitFor(find.text('Yadda saxlanıldı'));
    await logout();

    await login(email, password);
    await waitFor(find.text('Hesabın bağlıdır. Müdirə de.'));
  });
}
