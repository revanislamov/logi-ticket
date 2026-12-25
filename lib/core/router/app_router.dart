import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/domain/session.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/no_access_screen.dart';
import '../../features/chats/presentation/chat_screen.dart';
import '../../features/chats/presentation/chats_screen.dart';
import '../../features/company/domain/company.dart';
import '../../features/company/presentation/company_settings.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/home/presentation/menu_screen.dart';
import '../../features/inbox/presentation/inbox_screen.dart';
import '../../features/reports/presentation/report_screen.dart';
import '../../features/tasks/presentation/task_form_screen.dart';
import '../../features/tasks/presentation/task_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../../features/users/presentation/user_form_screen.dart';
import '../../features/users/presentation/users_screen.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/page_frame.dart';

const _gates = {'/splash', '/login', '/no-access'};

/// Hansı vəziyyətdə hansı səhifə açıq ola bilər. `null` = olduğu yerdə qal.
/// Bu yalnız görünüşdür, məlumatı Firestore qaydaları və server qoruyur.
@visibleForTesting
String? guard(Session? session, String location) {
  final target = switch (session) {
    null => '/splash',
    SignedOut() => '/login',
    NoAccess() => '/no-access',
    SignedIn(:final user) => switch (location) {
      _ when _gates.contains(location) => '/',
      _
          when !user.isManager &&
              (location.startsWith('/users') ||
                  location.startsWith('/company')) =>
        '/',
      _
          when !user.canCreate &&
              (location == '/tasks/new' || location.startsWith('/customers')) =>
        '/',
      '/report' when !user.seesReports => '/',
      _ => location,
    },
  };
  return target == location ? null : target;
}

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Session?>(ref.read(sessionProvider).value);
  // Girişdən əvvəl istənilən səhifə (bildirişdən və ya linkdən açılan).
  String? wanted;
  ref
    ..listen(sessionProvider, (_, next) => session.value = next.value)
    ..onDispose(session.dispose);

  /// Şirkət məlumatı lazım olan səhifə.
  Widget withCompany(Widget Function(Company company) build) => Consumer(
    builder: (context, ref, _) {
      final company = ref.watch(currentCompanyProvider);
      return company == null ? const SizedBox.shrink() : build(company);
    },
  );

  GoRoute page(String path, Widget Function(GoRouterState) build) =>
      GoRoute(path: path, builder: (context, state) => build(state));

  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final target = guard(session.value, location);
      if (session.value == null && !_gates.contains(location)) {
        wanted = location;
      }
      if (session.value is SignedIn && _gates.contains(location)) {
        final next = wanted;
        wanted = null;
        if (next != null) return guard(session.value, next) ?? next;
      }
      return target;
    },
    routes: [
      page(
        '/splash',
        (_) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      page('/login', (_) => const LoginScreen()),
      page('/no-access', (_) => const NoAccessScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: [
          for (final (path, screen) in const [
            ('/', TasksScreen()),
            ('/chats', ChatsScreen()),
            ('/menu', MenuScreen()),
          ])
            GoRoute(
              path: path,
              pageBuilder: (context, state) =>
                  NoTransitionPage(key: state.pageKey, child: screen),
            ),
        ],
      ),
      page('/inbox', (_) => const InboxScreen()),
      page('/tasks/new', (_) => const TaskFormScreen()),
      page('/tasks/:id', (s) => TaskScreen(id: s.pathParameters['id']!)),
      page(
        '/tasks/:id/edit',
        (s) => EditTaskScreen(id: s.pathParameters['id']!),
      ),
      page('/chat/:id', (s) => ChatScreen(id: s.pathParameters['id']!)),
      page('/customers', (_) => const CustomersScreen()),
      page('/customers/new', (_) => const CustomerScreen()),
      page('/customers/:id', (s) => CustomerScreen(id: s.pathParameters['id'])),
      page('/report', (_) => const ReportScreen()),
      page(
        '/users',
        (_) => withCompany(
          (company) => Builder(
            builder: (context) => PageFrame(
              title: AppLocalizations.of(context).usersTitle,
              fallback: '/menu',
              child: UsersList(company: company, basePath: '/users'),
            ),
          ),
        ),
      ),
      page(
        '/users/new',
        (_) => withCompany(
          (company) => UserFormScreen(company: company, fallback: '/users'),
        ),
      ),
      page(
        '/users/:uid',
        (s) => withCompany(
          (company) => EditUserScreen(
            company: company,
            uid: s.pathParameters['uid']!,
            fallback: '/users',
          ),
        ),
      ),
      page(
        '/company',
        (_) => withCompany(
          (company) => Builder(
            builder: (context) => PageFrame(
              title: AppLocalizations.of(context).companySettings,
              fallback: '/menu',
              child: CompanySettings(company: company),
            ),
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
