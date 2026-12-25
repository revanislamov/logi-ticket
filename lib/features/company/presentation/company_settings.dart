import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../data/company_repository.dart';
import '../domain/company.dart';
import 'company_logo.dart';

/// Şirkətin adı, loqosu, iş növləri, qrupları və rolları.
class CompanySettings extends ConsumerStatefulWidget {
  const CompanySettings({required this.company, super.key});

  final Company company;

  @override
  ConsumerState<CompanySettings> createState() => _CompanySettingsState();
}

class _CompanySettingsState extends ConsumerState<CompanySettings>
    with Submitting {
  static const _maxLogo = 150 * 1024;

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company.name);
  late var _roles = widget.company.roles;
  late var _groups = widget.company.groups;
  late var _jobTypes = widget.company.jobTypes;
  var _logoBusy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final repository = ref.read(companyRepositoryProvider);
    final saved = await submit(
      () => repository.save(
        widget.company.id,
        name: _name.text.trim(),
        roles: _roles,
        groups: _groups,
        jobTypes: _jobTypes,
      ),
    );
    if (saved && mounted) showNote(context, l.saved);
  }

  /// Yeni bəndlərin ID-sini server verir, saxlanandan sonra oradan götürülür.
  @override
  void didUpdateWidget(CompanySettings old) {
    super.didUpdateWidget(old);
    if (identical(old.company, widget.company)) return;
    _roles = widget.company.roles;
    _groups = widget.company.groups;
    _jobTypes = widget.company.jobTypes;
  }

  Future<void> _logo({required bool remove}) async {
    final l = AppLocalizations.of(context);
    final repository = ref.read(companyRepositoryProvider);
    setState(() => _logoBusy = true);
    AppFailure? failed;
    try {
      if (remove) {
        await repository.saveLogo(widget.company.id, null);
      } else {
        final picked = await ref.read(photoPickerProvider).pickLogo();
        if (picked != null) {
          if (picked.length > _maxLogo) throw AppFailure.badPhoto;
          await repository.saveLogo(widget.company.id, picked);
        }
      }
    } on AppFailure catch (e) {
      failed = e;
    } on Exception {
      failed = AppFailure.badPhoto;
    }
    if (!mounted) return;
    setState(() => _logoBusy = false);
    if (failed != null) {
      showNote(
        context,
        failed == AppFailure.badPhoto ? l.errorBadLogo : failed.message(l),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasLogo =
        ref.watch(companyLogoProvider(widget.company.id)).value != null;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              CompanyLogo(companyId: widget.company.id, size: 72),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      style: _small,
                      onPressed: _logoBusy ? null : () => _logo(remove: false),
                      child: Text(l.logoChoose),
                    ),
                    if (hasLogo)
                      OutlinedButton(
                        style: _small,
                        onPressed: _logoBusy ? null : () => _logo(remove: true),
                        child: Text(l.logoRemove),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _name,
            style: context.text.bodyLarge,
            decoration: InputDecoration(
              labelText: l.fieldCompanyName,
              helperText: l.companyCodeInfo(widget.company.code),
            ),
            validator: (v) => Validators.name(l, v),
          ),
          _NamedSection(
            title: l.jobTypesTitle,
            help: l.jobTypesHelp,
            add: l.jobTypeAdd,
            items: _jobTypes,
            onChanged: (v) => setState(() => _jobTypes = v),
          ),
          _NamedSection(
            title: l.groupsTitle,
            help: l.groupsHelp,
            add: l.groupAdd,
            items: _groups,
            onChanged: (v) => setState(() => _groups = v),
          ),
          _RolesSection(
            roles: _roles,
            onChanged: (v) => setState(() => _roles = v),
          ),
          const SizedBox(height: 28),
          if (failure case final failure?) ...[
            ErrorNotice(failure.message(l)),
            const SizedBox(height: 16),
          ],
          BusyButton(label: l.save, busy: busy, onPressed: _save),
        ],
      ),
    );
  }
}

final _small = OutlinedButton.styleFrom(
  minimumSize: const Size(48, 48),
  padding: const EdgeInsets.symmetric(horizontal: 18),
);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.help);

  final String title;
  final String help;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(title, style: context.text.titleLarge),
        Text(
          help,
          style: context.text.bodyMedium!.copyWith(
            color: context.colors.inkMuted,
          ),
        ),
      ],
    ),
  );
}

/// Adlardan ibarət siyahı: iş növləri və qruplar.
class _NamedSection extends StatelessWidget {
  const _NamedSection({
    required this.title,
    required this.help,
    required this.add,
    required this.items,
    required this.onChanged,
  });

  final String title;
  final String help;
  final String add;
  final List<NamedItem> items;
  final ValueChanged<List<NamedItem>> onChanged;

  Future<void> _edit(BuildContext context, [int? index]) async {
    final result = await _askName(
      context,
      title: index == null ? add : items[index].name,
      initial: index == null ? '' : items[index].name,
      canDelete: index != null,
    );
    if (result == null) return;
    final next = [...items];
    if (index == null) {
      next.add(NamedItem(id: null, name: result));
    } else if (result.isEmpty) {
      next.removeAt(index);
    } else {
      next[index] = NamedItem(id: items[index].id, name: result);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionTitle(title, help),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, item) in items.indexed)
            ActionChip(
              label: Text(item.name),
              onPressed: () => _edit(context, i),
            ),
          ActionChip(
            avatar: const Icon(Icons.add),
            label: Text(add),
            onPressed: () => _edit(context),
          ),
        ],
      ),
    ],
  );
}

/// Yeni ad, silinəndə boş mətn, imtinada `null`.
Future<String?> _askName(
  BuildContext context, {
  required String title,
  required String initial,
  required bool canDelete,
}) {
  final l = AppLocalizations.of(context);
  var value = initial;
  final form = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (context) {
      void done() {
        if (form.currentState!.validate()) {
          Navigator.of(context).pop(value.trim());
        }
      }

      return AlertDialog(
        title: Text(title),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: initial,
            autofocus: true,
            maxLength: 60,
            style: context.text.bodyLarge,
            decoration: InputDecoration(
              labelText: l.fieldItemName,
              counterText: '',
            ),
            validator: (v) => Validators.required(l, v),
            onChanged: (v) => value = v,
            onFieldSubmitted: (_) => done(),
          ),
        ),
        actions: [
          if (canDelete)
            TextButton(
              onPressed: () => Navigator.of(context).pop(''),
              child: Text(l.delete),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l.cancel),
          ),
          TextButton(onPressed: done, child: Text(l.ok)),
        ],
      );
    },
  );
}

class _RolesSection extends StatelessWidget {
  const _RolesSection({required this.roles, required this.onChanged});

  final List<CompanyRole> roles;
  final ValueChanged<List<CompanyRole>> onChanged;

  Future<void> _edit(BuildContext context, [int? index]) async {
    final result = await showModalBottomSheet<_RoleResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RoleSheet(index == null ? null : roles[index]),
    );
    if (result == null) return;
    final next = [...roles];
    if (index != null) next.removeAt(index);
    if (result.role case final role?) next.insert(index ?? next.length, role);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.rolesTitle, l.rolesHelp),
        for (final (i, role) in roles.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              onTap: () => _edit(context, i),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(role.name, style: context.text.titleMedium),
                        Text(
                          [
                            role.level.label(l),
                            if (role.canCreate) l.roleCreates,
                          ].join(' · '),
                          style: context.text.bodyMedium!.copyWith(
                            color: context.colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_outlined),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.roleAdd),
          onPressed: () => _edit(context),
        ),
      ],
    );
  }
}

/// `role == null` rolun silinməsidir.
class _RoleResult {
  const _RoleResult(this.role);

  final CompanyRole? role;
}

class _RoleSheet extends StatefulWidget {
  const _RoleSheet(this.role);

  final CompanyRole? role;

  @override
  State<_RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<_RoleSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.role?.name);
  late var _level = widget.role?.level ?? AccessLevel.worker;
  late var _canCreate = widget.role?.canCreate ?? false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final manager = _level == AccessLevel.manager;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 60,
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  labelText: l.fieldRoleName,
                  hintText: l.fieldRoleHint,
                  counterText: '',
                ),
                validator: (v) => Validators.required(l, v),
              ),
              Text(l.roleLevel, style: context.text.titleMedium),
              for (final level in AccessLevel.values)
                Semantics(
                  selected: _level == level,
                  child: Material(
                    color: _level == level
                        ? context.colors.accent
                        : context.colors.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppSize.fieldRadius),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => setState(() => _level = level),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            color: _level == level
                                ? context.colors.onAccent
                                : context.colors.ink,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                level.label(l),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(level.help(l)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.userCanCreate, style: context.text.titleMedium),
                value: manager || _canCreate,
                onChanged: manager
                    ? null
                    : (v) => setState(() => _canCreate = v),
              ),
              FilledButton(
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  Navigator.of(context).pop(
                    _RoleResult(
                      CompanyRole(
                        id: widget.role?.id,
                        name: _name.text.trim(),
                        level: _level,
                        canCreate: manager || _canCreate,
                      ),
                    ),
                  );
                },
                child: Text(l.ok),
              ),
              if (widget.role != null)
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pop(const _RoleResult(null)),
                  child: Text(l.roleDelete),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
