import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/domain/session.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/no_access_screen.dart';
import '../../features/home/presentation/app_shell.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/profile_screen.dart';
import '../../features/showcase/presentation/showcase_screen.dart';
import '../../features/users/presentation/user_form_screen.dart';
import '../../features/users/presentation/users_screen.dart';

const _gates = {'/splash', '/login', '/no-access'};

/// Hansı vəziyyətdə hansı səhifə açıq ola bilər. `null` = olduğu yerdə qal.
/// Bu yalnız görünüşdür, məlumatı Firestore qaydaları və funksiyalar qoruyur.
@visibleForTesting
String? guard(Session? session, String location) {
  if (!kReleaseMode && location == '/showcase') return null;
  final target = switch (session) {
    null => '/splash',
    SignedOut() => '/login',
    NoAccess() => '/no-access',
    SignedIn(:final user) =>
      _gates.contains(location) ||
              (location.startsWith('/users') && !user.isDirector)
          ? '/'
          : location,
  };
  return target == location ? null : target;
}

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Session?>(ref.read(sessionProvider).value);
  ref
    ..listen(sessionProvider, (_, next) => session.value = next.value)
    ..onDispose(session.dispose);

  final router = GoRouter(
    refreshListenable: session,
    redirect: (context, state) => guard(session.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/no-access',
        builder: (context, state) => const NoAccessScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: [
          for (final (path, screen) in const [
            ('/', HomeScreen()),
            ('/users', UsersScreen()),
            ('/profile', ProfileScreen()),
          ])
            GoRoute(
              path: path,
              pageBuilder: (context, state) =>
                  NoTransitionPage(key: state.pageKey, child: screen),
            ),
        ],
      ),
      GoRoute(
        path: '/users/new',
        builder: (context, state) => const UserFormScreen(),
      ),
      GoRoute(
        path: '/users/:uid',
        builder: (context, state) =>
            EditUserScreen(uid: state.pathParameters['uid']!),
      ),
      if (!kReleaseMode)
        GoRoute(
          path: '/showcase',
          builder: (context, state) => const ShowcaseScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
