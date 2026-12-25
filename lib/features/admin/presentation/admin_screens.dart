import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_mark.dart';
import '../../../core/widgets/backdrop.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../company/data/company_repository.dart';
import '../../company/domain/company.dart';
import '../../company/presentation/company_logo.dart';
import '../../company/presentation/company_settings.dart';
import '../../auth/domain/app_user.dart';
import '../../users/data/users_repository.dart';
import '../../users/presentation/users_screen.dart';

class CompaniesScreen extends ConsumerWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(AppSize.gutter),
                children: [
                  Row(
                    children: [
                      const Expanded(child: AppMark(withName: true)),
                      IconButton(
                        tooltip: l.signOut,
                        icon: const Icon(Icons.logout),
                        onPressed: () =>
                            ref.read(authRepositoryProvider).signOut(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  if (ref.watch(managerResetsProvider).value case final resets?
                      when resets.isNotEmpty) ...[
                    Text(l.resetRequests, style: context.text.headlineMedium),
                    const SizedBox(height: 12),
                    for (final user in resets)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ResetTile(user),
                      ),
                    const SizedBox(height: 24),
                  ],
                  Text(l.adminCompanies, style: context.text.displayMedium),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    icon: const Icon(Icons.add_business_outlined),
                    label: Text(l.adminNewCompany),
                    onPressed: () => context.push('/new'),
                  ),
                  const SizedBox(height: 16),
                  ...switch (ref.watch(companiesProvider)) {
                    AsyncValue(value: []) => [
                      CenteredNotice(
                        icon: Icons.business_outlined,
                        title: l.adminNoCompanies,
                        body: l.adminNoCompaniesBody,
                      ),
                    ],
                    AsyncValue(:final value?) => [
                      for (final c in value)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _CompanyTile(c),
                        ),
                    ],
                    AsyncError() => [
                      ErrorNotice(AppFailure.unknown.message(l)),
                    ],
                    _ => const [Loading()],
                  },
                  const SizedBox(height: 32),
                  const LanguagePicker(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Parolunu unudan rəhbər. Basanda onun hesabı açılır.
class _ResetTile extends StatelessWidget {
  const _ResetTile(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: () => context.push('/c/${user.companyId}/users/${user.uid}'),
    child: Row(
      spacing: 16,
      children: [
        Icon(Icons.key_outlined, color: context.colors.accent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: context.text.titleLarge),
              Text(
                '${user.username} · ${shortTime(context, user.resetAskedAt)}',
                style: context.text.bodyMedium!.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}

class _CompanyTile extends StatelessWidget {
  const _CompanyTile(this.company);

  final Company company;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Panel(
      onTap: () => context.push('/c/${company.id}'),
      child: Row(
        spacing: 16,
        children: [
          CompanyLogo(companyId: company.id, size: 48),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(company.name, style: context.text.titleLarge),
                Text(
                  company.code,
                  style: context.text.bodyMedium!.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          if (!company.active) ...[
            const Icon(Icons.pause_circle_outline, size: 20),
            Text(l.companyPaused, style: context.text.labelMedium),
          ] else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class NewCompanyScreen extends ConsumerStatefulWidget {
  const NewCompanyScreen({super.key});

  @override
  ConsumerState<NewCompanyScreen> createState() => _NewCompanyScreenState();
}

class _NewCompanyScreenState extends ConsumerState<NewCompanyScreen>
    with Submitting {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _manager = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _code, _manager, _username, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _create() async {
    if (busy || !validForm(_form)) return;
    final l = AppLocalizations.of(context);
    final code = _code.text.trim().toLowerCase();
    var login = '';
    final created = await submit(() async {
      login = await ref
          .read(companyRepositoryProvider)
          .create(
            name: _name.text.trim(),
            code: code,
            managerName: _manager.text.trim(),
            username: _username.text.trim().toLowerCase(),
            password: _password.text,
          );
    });
    if (!created || !mounted) return;
    showNote(context, l.userCreated(login));
    context.go('/c/$code');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PageFrame(
      title: l.adminNewCompany,
      fallback: '/',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            TextFormField(
              controller: _name,
              style: context.text.bodyLarge,
              decoration: InputDecoration(labelText: l.fieldCompanyName),
              validator: (v) => Validators.name(l, v),
            ),
            TextFormField(
              controller: _code,
              autocorrect: false,
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                labelText: l.fieldCompanyCode,
                helperText: l.fieldCodeHelper,
              ),
              validator: (v) => Validators.code(l, v),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text(l.adminFirstManager, style: context.text.titleLarge),
            TextFormField(
              controller: _manager,
              textCapitalization: TextCapitalization.words,
              style: context.text.bodyLarge,
              decoration: InputDecoration(labelText: l.fieldName),
              validator: (v) => Validators.name(l, v),
            ),
            TextFormField(
              controller: _username,
              autocorrect: false,
              enableSuggestions: false,
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                labelText: l.fieldUsername,
                suffixText: '.${_code.text.trim().toLowerCase()}',
                helperText: l.fieldUsernameHelper,
              ),
              validator: (v) => Validators.username(l, v),
            ),
            PasswordField(
              controller: _password,
              label: l.fieldFirstPassword,
              helper: l.fieldPasswordHelper,
              validator: (v) => Validators.password(l, v),
            ),
            if (failure case final failure?) ErrorNotice(failure.message(l)),
            BusyButton(label: l.adminCreate, busy: busy, onPressed: _create),
          ],
        ),
      ),
    );
  }
}

/// Bir şirkət: işçilər, ayarlar və dayandırma.
class CompanyScreen extends ConsumerStatefulWidget {
  const CompanyScreen(this.company, {super.key});

  final Company company;

  @override
  ConsumerState<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends ConsumerState<CompanyScreen> with Submitting {
  var _settings = false;

  Future<void> _toggle() async {
    final l = AppLocalizations.of(context);
    final company = widget.company;
    if (company.active) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.companyPauseAsk(company.name)),
          content: Text(l.companyPauseHelp),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.companyPause),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    final ok = await submit(
      () => ref
          .read(companyRepositoryProvider)
          .setActive(company.id, active: !company.active),
    );
    if (!ok && mounted) {
      showNote(context, (failure ?? AppFailure.unknown).message(l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final company = widget.company;
    return PageFrame(
      title: company.name,
      fallback: '/',
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (!company.active) ErrorNotice(l.companyPausedTitle),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (settings, label) in [
                (false, l.usersTitle),
                (true, l.companySettings),
              ])
                ChoiceChip(
                  showCheckmark: false,
                  label: Text(label),
                  selected: _settings == settings,
                  onSelected: (_) => setState(() => _settings = settings),
                ),
            ],
          ),
          if (_settings)
            CompanySettings(company: company)
          else
            UsersList(company: company, basePath: '/c/${company.id}/users'),
          const Divider(height: 40),
          OutlinedButton.icon(
            icon: Icon(
              company.active
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline,
            ),
            label: Text(company.active ? l.companyPause : l.companyResume),
            onPressed: busy ? null : _toggle,
          ),
        ],
      ),
    );
  }
}
