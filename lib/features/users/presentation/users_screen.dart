import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/app_user.dart';
import '../../company/domain/company.dart';
import '../data/users_repository.dart';

/// Şirkətin işçiləri. Tətbiqdə rəhbər, admin panelində platforma admini açır.
class UsersList extends ConsumerWidget {
  const UsersList({required this.company, required this.basePath, super.key});

  final Company company;

  /// `/users` və ya `/c/<şirkət>/users`.
  final String basePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.person_add_alt),
          label: Text(l.userAdd),
          onPressed: () => context.push('$basePath/new'),
        ),
        const SizedBox(height: 4),
        ...switch (ref.watch(usersProvider(company.id))) {
          AsyncValue(:final value?) => [
            // Parol gözləyənlər yuxarıda.
            for (final user in [
              ...value.where((u) => u.resetAskedAt != null),
              ...value.where((u) => u.resetAskedAt == null),
            ])
              _UserTile(
                user,
                company: company,
                onTap: () => context.push('$basePath/${user.uid}'),
              ),
          ],
          AsyncError() => [ErrorNotice(AppFailure.unknown.message(l))],
          _ => const [Loading()],
        },
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile(this.user, {required this.company, required this.onTap});

  final AppUser user;
  final Company company;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = context.text.bodyMedium!.copyWith(
      color: context.colors.inkMuted,
    );
    return Panel(
      onTap: onTap,
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(user.name, style: context.text.titleLarge),
                Text(
                  [
                    company.roleName(user.roleId),
                    ?company.groupName(user.groupId),
                  ].join(' · '),
                  style: context.text.bodyLarge,
                ),
                Text(user.username, style: muted),
              ],
            ),
          ),
          if (!user.active)
            _Mark(Icons.lock_outline, l.userBlocked)
          else if (user.resetAskedAt != null)
            _Mark(Icons.key_outlined, l.resetWaiting)
          else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Icon(icon, size: 20),
      Text(label, style: context.text.labelMedium),
    ],
  );
}
