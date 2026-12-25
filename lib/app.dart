import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/settings/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/inbox/data/push.dart';
import 'l10n/app_localizations.dart';

/// Tətbiqin və admin panelinin ortaq çərçivəsi: tema, dil və marşrut.
class AppFrame extends ConsumerWidget {
  const AppFrame({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.night,
    locale: ref.watch(localeProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: router,
  );
}

class AreaTicketApp extends ConsumerStatefulWidget {
  const AreaTicketApp({super.key});

  @override
  ConsumerState<AreaTicketApp> createState() => _AreaTicketAppState();
}

class _AreaTicketAppState extends ConsumerState<AreaTicketApp> {
  StreamSubscription<RemoteMessage>? _opened;

  @override
  void initState() {
    super.initState();
    if (!ref.read(pushEnabledProvider)) return;
    void open(RemoteMessage? message) {
      final target = message == null ? null : pushTarget(message.data);
      if (target != null && mounted) ref.read(routerProvider).go(target);
    }

    _opened = FirebaseMessaging.onMessageOpenedApp.listen(open);
    unawaited(FirebaseMessaging.instance.getInitialMessage().then(open));
  }

  @override
  void dispose() {
    unawaited(_opened?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(pushRegistrationProvider);
    return AppFrame(router: ref.watch(routerProvider));
  }
}
