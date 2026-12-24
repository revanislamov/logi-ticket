import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import 'app_shell.dart';

/// Tapşırıqlar ekranı. Siyahı növbəti mərhələdə gələcək, indi boş vəziyyətdir.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    return ListView(
      padding: shellPadding,
      children: [
        Text(
          l.homeGreeting(user?.name ?? ''),
          style: context.text.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(user?.role.label(l) ?? '', style: context.text.titleMedium),
        const SizedBox(height: 48),
        CenteredNotice(
          icon: Icons.checklist,
          title: l.tasksEmptyTitle,
          body: l.tasksEmptyBody,
        ),
      ],
    );
  }
}
