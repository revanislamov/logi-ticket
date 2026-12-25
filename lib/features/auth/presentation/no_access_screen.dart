import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/backdrop.dart';
import '../../../core/widgets/notice.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import '../domain/session.dart';

class NoAccessScreen extends ConsumerWidget {
  const NoAccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final paused = switch (ref.watch(sessionProvider).value) {
      NoAccess(:final companyPaused) => companyPaused,
      _ => false,
    };
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: CenteredNotice(
            icon: Icons.lock_outline,
            title: paused ? l.companyPausedTitle : l.noAccessTitle,
            body: paused ? l.companyPausedBody : l.noAccessBody,
            action: OutlinedButton(
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
              child: Text(l.signOut),
            ),
          ),
        ),
      ),
    );
  }
}
