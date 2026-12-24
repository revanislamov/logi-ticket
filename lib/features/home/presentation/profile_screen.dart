import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import 'app_shell.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    return ListView(
      padding: shellPadding,
      children: [
        Text(user.name, style: context.text.displayMedium),
        const SizedBox(height: 8),
        Text(user.role.label(l), style: context.text.titleMedium),
        const SizedBox(height: 4),
        Text(user.email, style: context.text.bodyLarge),
        const SizedBox(height: 36),
        OutlinedButton.icon(
          icon: const Icon(Icons.contrast),
          label: Text(l.themeToggle),
          onPressed: () => ref
              .read(themeModeProvider.notifier)
              .toggle(Theme.of(context).brightness),
        ),
        const SizedBox(height: LogiSize.gap),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l.signOut),
          onPressed: () => ref.read(authRepositoryProvider).signOut(),
        ),
      ],
    );
  }
}
