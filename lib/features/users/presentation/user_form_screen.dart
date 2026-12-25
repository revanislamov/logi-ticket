import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../company/data/company_repository.dart';
import '../../company/domain/company.dart';
import '../../company/presentation/role_sheet.dart';
import '../data/users_repository.dart';

/// Mövcud işçini siyahıdan tapıb formanı açır.
class EditUserScreen extends ConsumerWidget {
  const EditUserScreen({
    required this.company,
    required this.uid,
    required this.fallback,
    super.key,
  });

  final Company company;
  final String uid;
  final String fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(usersProvider(company.id));
    final users = loaded.value;
    final user = users?.where((u) => u.uid == uid).firstOrNull;
    if (user != null) {
      return UserFormScreen(
        key: ValueKey(uid),
        company: company,
        fallback: fallback,
        user: user,
      );
    }
    final l = AppLocalizations.of(context);
    return PageFrame(
      title: '',
      fallback: fallback,
      child: loaded.hasError
          ? ErrorNotice(AppFailure.ofRead(loaded.error!).message(l))
          : users == null
          ? const Loading()
          : CenteredNotice(
              icon: Icons.person_off_outlined,
              title: l.userNotFoundTitle,
              body: l.userNotFoundBody,
            ),
    );
  }
}

/// Yeni işçi (`user == null`) və ya mövcud işçinin redaktəsi.
class UserFormScreen extends ConsumerStatefulWidget {
  const UserFormScreen({
    required this.company,
    required this.fallback,
    this.user,
    super.key,
  });

  final Company company;
  final String fallback;
  final AppUser? user;

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen>
    with Submitting {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  final _username = TextEditingController();
  final _password = TextEditingController();
  late var _role = _initialRole();
  late var _groupId = widget.user?.groupId;
  late var _canCreate = widget.user?.canCreate ?? _role.canCreate;
  late var _active = widget.user?.active ?? true;

  /// Burada açılan rol, şirkət sənədi yenilənənə qədər.
  CompanyRole? _addedRole;

  List<CompanyRole> get _roles => [
    ...widget.company.roles,
    if (_addedRole case final added?
        when !widget.company.roles.any((r) => r.id == added.id))
      added,
  ];

  CompanyRole _initialRole() {
    final roles = widget.company.roles;
    return roles.firstWhere(
      (r) => widget.user == null
          ? r.level == AccessLevel.worker
          : r.id == widget.user!.roleId,
      orElse: () => roles.first,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (busy || !validForm(_form)) return;
    final l = AppLocalizations.of(context);
    final repository = ref.read(usersRepositoryProvider);
    final user = widget.user;
    final rights = UserRights(
      roleId: _role.id!,
      groupId: _groupId,
      // Roldan fərqlənmirsə, yazılmır: rol dəyişəndə işçi də dəyişsin.
      createOverride:
          _role.level == AccessLevel.manager || _canCreate == _role.canCreate
          ? null
          : _canCreate,
    );
    var login = '';
    final saved = await submit(() async {
      if (user == null) {
        login = await repository.createUser(
          widget.company.id,
          name: _name.text.trim(),
          username: _username.text.trim().toLowerCase(),
          password: _password.text,
          rights: rights,
        );
        return;
      }
      await repository.updateUser(
        widget.company.id,
        user.uid,
        name: _name.text.trim(),
        rights: rights,
        active: _active,
      );
      if (_password.text.isNotEmpty) {
        await repository.setPassword(
          widget.company.id,
          user.uid,
          _password.text,
        );
      }
    });
    if (!saved || !mounted) return;
    showNote(context, user == null ? l.userCreated(login) : l.saved);
    PageFrame.leave(context, widget.fallback);
  }

  /// Yeni rol şirkətə dərhal yazılır və bu işçi üçün seçilir.
  Future<void> _addRole() async {
    final l = AppLocalizations.of(context);
    final draft = (await showRoleSheet(context, null))?.role;
    if (draft == null || !mounted) return;
    final random = Random.secure();
    final role = CompanyRole(
      id: [for (var i = 0; i < 8; i++) random.nextInt(16).toRadixString(16)]
          .join(),
      name: draft.name,
      level: draft.level,
      canCreate: draft.canCreate,
    );
    final company = widget.company;
    final saved = await submit(
      () => ref
          .read(companyRepositoryProvider)
          .save(
            company.id,
            name: company.name,
            roles: [...company.roles, role],
            groups: company.groups,
            jobTypes: company.jobTypes,
          ),
    );
    if (!mounted) return;
    if (!saved) {
      showNote(context, (failure ?? AppFailure.unknown).message(l));
      return;
    }
    setState(() {
      _addedRole = role;
      _role = role;
      _canCreate = role.canCreate;
    });
  }

  Future<void> _dismissReset() async {
    final done = await submit(
      () => ref
          .read(usersRepositoryProvider)
          .dismissReset(widget.company.id, widget.user!.uid),
    );
    // Xəta formanın sonunda qalır, düymə isə yuxarıdadır.
    if (!done && mounted) {
      final l = AppLocalizations.of(context);
      showNote(context, (failure ?? AppFailure.unknown).message(l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = widget.user;
    // Rəhbər öz rolunu ala və öz hesabını bağlaya bilməz.
    final isSelf =
        user != null && user.uid == ref.watch(currentUserProvider)?.uid;

    return PageFrame(
      title: user?.name ?? l.userNewTitle,
      fallback: widget.fallback,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null) ...[
              Text(
                l.userLogin(user.username),
                style: context.text.bodyLarge!.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (user?.resetAskedAt != null) ...[
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Icon(Icons.key_outlined, color: context.colors.accent),
                        Expanded(
                          child: Text(
                            l.resetWaiting,
                            style: context.text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    Text(l.resetHelp, style: context.text.bodyMedium),
                    OutlinedButton(
                      onPressed: busy ? null : _dismissReset,
                      child: Text(l.resetDismiss),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: context.text.bodyLarge,
              decoration: InputDecoration(labelText: l.fieldName),
              validator: (v) => Validators.name(l, v),
            ),
            if (user == null) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _username,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enableSuggestions: false,
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  labelText: l.fieldUsername,
                  suffixText: '.${widget.company.code}',
                  helperText: l.fieldUsernameHelper,
                ),
                validator: (v) => Validators.username(l, v),
              ),
            ],
            if (!isSelf) ...[
              const SizedBox(height: 28),
              Text(l.fieldRole, style: context.text.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in _roles)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(role.name),
                      selected: _role.id == role.id,
                      onSelected: (_) => setState(() {
                        _role = role;
                        _canCreate = role.canCreate;
                      }),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add),
                    label: Text(l.roleAdd),
                    onPressed: busy ? null : _addRole,
                  ),
                  const SizedBox(height: 12),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _role.level.help(l),
                style: context.text.bodyMedium!.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 16),
            PasswordField(
              controller: _password,
              label: user == null ? l.fieldFirstPassword : l.fieldNewPassword,
              helper: user == null
                  ? l.fieldPasswordHelper
                  : l.fieldNewPasswordHelper,
              validator: (v) => user != null && (v ?? '').isEmpty
                  ? null
                  : Validators.password(l, v),
            ),
            if (widget.company.groups.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text(l.fieldGroup, style: context.text.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final group in widget.company.groups)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(group.name),
                      selected: _groupId == group.id,
                      onSelected: (on) =>
                          setState(() => _groupId = on ? group.id : null),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            if (_role.level != AccessLevel.manager)
              SwitchListTile(
                key: const ValueKey('canCreate'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.userCanCreate, style: context.text.titleMedium),
                subtitle: Text(
                  l.userCanCreateHelp,
                  style: context.text.bodyMedium,
                ),
                value: _canCreate,
                onChanged: (v) => setState(() => _canCreate = v),
              ),
            if (user != null && !isSelf)
              SwitchListTile(
                key: const ValueKey('active'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.userActive, style: context.text.titleMedium),
                subtitle: Text(
                  l.userActiveHelp,
                  style: context.text.bodyMedium,
                ),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
            const SizedBox(height: 24),
            if (failure case final failure?) ...[
              ErrorNotice(failure.message(l)),
              const SizedBox(height: 16),
            ],
            BusyButton(
              label: user == null ? l.userCreateAction : l.save,
              busy: busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
