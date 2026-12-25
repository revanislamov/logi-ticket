import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/backdrop.dart';
import '../../../core/widgets/floating_nav.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../company/presentation/company_logo.dart';
import '../../inbox/data/inbox_repository.dart';

/// Daxil olmuş işçinin çərçivəsi: yuxarıda şirkət və bildirişlər, aşağıda menyu.
class AppShell extends ConsumerWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final company = ref.watch(currentCompanyProvider);
    final unreadTasks = ref.watch(unreadTasksProvider);
    final unreadChats = ref.watch(unreadChatsProvider).length;
    final tabs = [
      ('/', FloatingNavItem(Icons.confirmation_number_outlined, l.navTasks)),
      (
        '/chats',
        FloatingNavItem(
          Icons.chat_bubble_outline,
          l.navChat,
          badge: unreadChats,
        ),
      ),
      ('/menu', FloatingNavItem(Icons.grid_view_outlined, l.navMenu)),
    ];
    final index = tabs.indexWhere((t) => t.$1 == location);
    return Scaffold(
      extendBody: true,
      body: Backdrop(
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSize.gutter,
                      12,
                      AppSize.gutter,
                      12,
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        if (company != null) CompanyLogo(companyId: company.id),
                        Expanded(
                          child: Text(
                            company?.name ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: l.inboxTitle,
                          icon: Badge.count(
                            count: unreadTasks,
                            isLabelVisible: unreadTasks > 0,
                            backgroundColor: context.colors.accent,
                            textColor: context.colors.onAccent,
                            child: const Icon(Icons.notifications_none),
                          ),
                          onPressed: () => context.push('/inbox'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSize.gutter,
          0,
          AppSize.gutter,
          16,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FloatingNav(
                index: index < 0 ? 0 : index,
                items: [for (final t in tabs) t.$2],
                onSelected: (i) => context.go(tabs[i].$1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menyunun altında qalmamaq üçün siyahıların aşağı boşluğu.
const double shellBottom = 120;
const shellPadding = EdgeInsets.fromLTRB(
  AppSize.gutter,
  8,
  AppSize.gutter,
  shellBottom,
);
