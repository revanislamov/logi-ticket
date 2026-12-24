import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/notice.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';

class NoAccessScreen extends ConsumerWidget {
  const NoAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: CenteredNotice(
          icon: Icons.lock_outline,
          title: l.noAccessTitle,
          body: l.noAccessBody,
          action: OutlinedButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: Text(l.signOut),
          ),
        ),
      ),
    );
  }
}
