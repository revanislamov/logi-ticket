import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../core/widgets/floating_nav.dart';
import '../../../core/widgets/logi_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';

/// Daxil olmuş işçinin əsas çərçivəsi: loqo yuxarıda, üzən menyu aşağıda.
class AppShell extends ConsumerWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isDirector = ref.watch(currentUserProvider)?.isDirector ?? false;
    final tabs = [
      ('/', FloatingNavItem(Icons.checklist, l.navTasks)),
      if (isDirector)
        ('/users', FloatingNavItem(Icons.group_outlined, l.navUsers)),
      ('/profile', FloatingNavItem(Icons.person_outline, l.navProfile)),
    ];
    final index = tabs.indexWhere((t) => t.$1 == location);
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    LogiSize.gutter,
                    16,
                    LogiSize.gutter,
                    16,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LogiLogo(),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          LogiSize.gutter,
          0,
          LogiSize.gutter,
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
const shellPadding = EdgeInsets.fromLTRB(
  LogiSize.gutter,
  8,
  LogiSize.gutter,
  128,
);
