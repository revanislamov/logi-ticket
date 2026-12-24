import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/logi_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/app_user.dart';
import '../../home/presentation/app_shell.dart';
import '../data/users_repository.dart';

/// Müdirin işçi siyahısı.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final users = ref.watch(usersProvider);
    return ListView(
      padding: shellPadding,
      children: [
        Text(l.usersTitle, style: context.text.displayMedium),
        const SizedBox(height: 20),
        FilledButton.icon(
          icon: const Icon(Icons.person_add_alt),
          label: Text(l.userAdd),
          onPressed: () => context.push('/users/new'),
        ),
        const SizedBox(height: 20),
        switch (users) {
          AsyncValue(:final value?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: LogiSize.gap,
            children: [for (final user in value) _UserTile(user)],
          ),
          AsyncError() => ErrorNotice(AppFailure.unknown.message(l)),
          _ => const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.logi;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(LogiSize.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/users/${user.uid}'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            spacing: 16,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(user.name, style: context.text.titleLarge),
                    Text(user.role.label(l), style: context.text.titleMedium),
                    Text(
                      user.email,
                      style: context.text.bodyMedium!.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!user.active)
                Row(
                  spacing: 6,
                  children: [
                    const Icon(Icons.lock_outline, size: 20),
                    Text(l.userBlocked, style: context.text.labelMedium),
                  ],
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
