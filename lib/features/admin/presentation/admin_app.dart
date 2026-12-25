import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/no_access_screen.dart';
import '../../company/data/company_repository.dart';
import '../../company/domain/company.dart';
import '../../users/presentation/user_form_screen.dart';
import 'admin_screens.dart';

/// Platforma admini: `true`, girişsiz `null`, başqa hesab `false`.
final adminProvider = StreamProvider<bool?>(
  (ref) => ref.watch(authRepositoryProvider).watchAdmin(),
);

final adminRouterProvider = Provider<GoRouter>((ref) {
  final access = ValueNotifier(ref.read(adminProvider));
  ref
    ..listen(adminProvider, (_, next) => access.value = next)
    ..onDispose(access.dispose);

  Widget withCompany(GoRouterState state, Widget Function(Company) build) =>
      Consumer(
        builder: (context, ref, _) {
          final loaded = ref.watch(
            companyProvider(state.pathParameters['cid']!),
          );
          if (loaded.value case final company?) return build(company);
          final error = loaded.error ?? AppFailure.notAvailable;
          return PageFrame(
            title: '',
            fallback: '/',
            child: loaded.isLoading
                ? const Loading()
                : ErrorNotice(
                    AppFailure.ofRead(error)
                        .message(AppLocalizations.of(context)),
                  ),
          );
        },
      );

  final router = GoRouter(
    refreshListenable: access,
    redirect: (context, state) =>
        adminGuard(access.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(admin: true),
      ),
      GoRoute(path: '/no-access', builder: (_, _) => const NoAccessScreen()),
      GoRoute(path: '/', builder: (_, _) => const CompaniesScreen()),
      GoRoute(path: '/new', builder: (_, _) => const NewCompanyScreen()),
      GoRoute(
        path: '/c/:cid',
        builder: (_, state) => withCompany(state, CompanyScreen.new),
      ),
      GoRoute(
        path: '/c/:cid/users/new',
        builder: (_, state) => withCompany(
          state,
          (c) => UserFormScreen(company: c, fallback: '/c/${c.id}'),
        ),
      ),
      GoRoute(
        path: '/c/:cid/users/:uid',
        builder: (_, state) => withCompany(
          state,
          (c) => EditUserScreen(
            company: c,
            uid: state.pathParameters['uid']!,
            fallback: '/c/${c.id}',
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

@visibleForTesting
String? adminGuard(AsyncValue<bool?> access, String location) {
  const gates = {'/splash', '/login', '/no-access'};
  final target = switch (access) {
    AsyncData(value: true) => gates.contains(location) ? '/' : location,
    AsyncData(value: false) => '/no-access',
    AsyncData(value: null) => '/login',
    _ => '/splash',
  };
  return target == location ? null : target;
}

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AppFrame(router: ref.watch(adminRouterProvider));
}
