import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../inbox/data/push.dart';
import 'app_shell.dart';

/// Profil, rola görə açılan bölmələr, dil və çıxış.
class MenuScreen extends ConsumerWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final company = ref.watch(currentCompanyProvider);
    if (user == null || company == null) return const SizedBox.shrink();
    final sections = [
      if (user.canCreate)
        ('/customers', Icons.contacts_outlined, l.customersTitle),
      if (user.seesReports)
        ('/report', Icons.bar_chart_outlined, l.reportTitle),
      if (user.isManager) ...[
        ('/users', Icons.group_outlined, l.usersTitle),
        ('/company', Icons.tune, l.companySettings),
      ],
    ];
    return ListView(
      padding: shellPadding,
      children: [
        Text(user.name, style: context.text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          [
            company.roleName(user.roleId),
            ?company.groupName(user.groupId),
            user.username,
          ].join(' · '),
          style: context.text.bodyLarge!.copyWith(
            color: context.colors.inkMuted,
          ),
        ),
        const SizedBox(height: 24),
        if (sections.isNotEmpty)
          Panel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, (path, icon, label)) in sections.indexed) ...[
                  if (i > 0) const Divider(indent: 60),
                  ListTile(
                    minTileHeight: 60,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18),
                    leading: Icon(icon, color: context.colors.inkMuted),
                    title: Text(label, style: context.text.titleMedium),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: context.colors.inkMuted,
                    ),
                    onTap: () => context.push(path),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSize.section),
        Text(l.language, style: context.text.titleMedium),
        const SizedBox(height: 12),
        const LanguagePicker(),
        const SizedBox(height: AppSize.section),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l.signOut),
          onPressed: () async {
            final out = ref.read(signOutProvider);
            final sure = await confirm(
              context,
              title: l.signOutAsk,
              body: l.signOutHelp,
              action: l.signOut,
            );
            if (sure) await out();
          },
        ),
      ],
    );
  }
}
