import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../core/widgets/page_frame.dart';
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
        Text(user.name, style: context.text.displayMedium),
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
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 640 ? 4 : 2;
            final width =
                (box.maxWidth - (columns - 1) * AppSize.gap) / columns;
            return Wrap(
              spacing: AppSize.gap,
              runSpacing: AppSize.gap,
              children: [
                for (final (path, icon, label) in sections)
                  SizedBox(
                    width: width,
                    child: Panel(
                      onTap: () => context.push(path),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 20,
                        children: [
                          Icon(icon, size: 28, color: context.colors.accent),
                          Text(label, style: context.text.titleMedium),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSize.section),
        Text(l.language, style: context.text.titleLarge),
        const SizedBox(height: 12),
        const LanguagePicker(),
        const SizedBox(height: AppSize.section),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(l.signOut),
          onPressed: () => ref.read(signOutProvider)(),
        ),
      ],
    );
  }
}
