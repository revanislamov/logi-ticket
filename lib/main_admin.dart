import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/admin/presentation/admin_app.dart';
import 'core/firebase/firebase_bootstrap.dart';
import 'core/settings/locale_provider.dart';

/// Admin paneli: ayrıca web sayt, `flutter build web -t lib/main_admin.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (_, language) = await (bootstrapFirebase(), savedLanguage()).wait;
  runApp(
    ProviderScope(
      overrides: [initialLanguageProvider.overrideWithValue(language)],
      child: const AdminApp(),
    ),
  );
}
