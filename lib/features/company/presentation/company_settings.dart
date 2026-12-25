import 'dart:typed_data';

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
import 'logo_editor.dart';
import 'role_sheet.dart';

/// Şirkətin adı, loqosu, iş növləri, qrupları və rolları.
class CompanySettings extends ConsumerStatefulWidget {
  const CompanySettings({required this.company, super.key});

  final Company company;

  @override
  ConsumerState<CompanySettings> createState() => _CompanySettingsState();
}

class _CompanySettingsState extends ConsumerState<CompanySettings>
    with Submitting {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company.name);
  late var _roles = widget.company.roles;
  late var _groups = widget.company.groups;
  late var _jobTypes = widget.company.jobTypes;
  var _logoBusy = false;

  /// Saxlanmamış dəyişiklik var: başqa cihazdan gələn yenilik onu silməsin.
  var _edited = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (busy || !validForm(_form)) return;
    final l = AppLocalizations.of(context);
    final repository = ref.read(companyRepositoryProvider);
    // Yeni bəndlərin ID-si cavabdan əvvəl də gələ bilər.
    _edited = false;
    final saved = await submit(
      () => repository.save(
        widget.company.id,
        name: _name.text.trim(),
        roles: _roles,
        groups: _groups,
        jobTypes: _jobTypes,
      ),
    );
    if (!saved) _edited = true;
    if (saved && mounted) showNote(context, l.saved);
  }

  void _edit(VoidCallback change) => setState(() {
    _edited = true;
    change();
  });

  /// Yeni bəndlərin ID-sini server verir, saxlanandan sonra oradan götürülür.
  @override
  void didUpdateWidget(CompanySettings old) {
    super.didUpdateWidget(old);
    if (identical(old.company, widget.company) || _edited) return;
    _roles = widget.company.roles;
    _groups = widget.company.groups;
    _jobTypes = widget.company.jobTypes;
  }

  /// Yeni şəkil seçir və ya mövcud loqonu (`current`) yenidən yerləşdirir.
  Future<void> _placeLogo([Uint8List? current]) => _logo(() async {
    final repository = ref.read(companyRepositoryProvider);
    final id = widget.company.id;
    final source = current == null
        ? await ref.read(photoPickerProvider).pickLogo()
        : await repository.logoSource(id) ?? current;
    if (source == null || !mounted) return false;
    final placed = await showLogoEditor(
      context,
      source: source,
      companyName: widget.company.name,
    );
    if (placed == null) return false;
    await repository.saveLogo(
      id,
      placed,
      // Çox böyük şəkil saxlanmır, onda "Yerini düzəlt" hazır loqodan başlayır.
      source: source.length <= maxPhotoBytes ? source : null,
    );
    return true;
  });

  Future<void> _removeLogo() => _logo(() async {
    final l = AppLocalizations.of(context);
    final sure = await confirm(
      context,
      title: l.logoRemoveAsk,
      action: l.logoRemove,
    );
    if (!sure) return false;
    await ref.read(companyRepositoryProvider).saveLogo(widget.company.id, null);
    return true;
  });

  Future<void> _logo(Future<bool> Function() action) async {
    final l = AppLocalizations.of(context);
    setState(() => _logoBusy = true);
    AppFailure? failed;
    var done = false;
    try {
      done = await action();
    } on AppFailure catch (e) {
      failed = e;
    } on Exception {
      failed = AppFailure.badPhoto;
    }
    if (!mounted) return;
    setState(() => _logoBusy = false);
    if (done) showNote(context, l.saved);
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
    final logo = ref.watch(companyLogoProvider(widget.company.id)).value;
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
                      onPressed: _logoBusy ? null : _placeLogo,
                      child: Text(l.logoChoose),
                    ),
                    if (logo != null) ...[
                      OutlinedButton(
                        style: _small,
                        onPressed: _logoBusy ? null : () => _placeLogo(logo),
                        child: Text(l.logoAdjust),
                      ),
                      OutlinedButton(
                        style: _small,
                        onPressed: _logoBusy ? null : _removeLogo,
                        child: Text(l.logoRemove),
                      ),
                    ],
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
            onChanged: (v) => _edit(() => _jobTypes = v),
          ),
          _NamedSection(
            title: l.groupsTitle,
            help: l.groupsHelp,
            add: l.groupAdd,
            items: _groups,
            onChanged: (v) => _edit(() => _groups = v),
          ),
          _RolesSection(
            roles: _roles,
            onChanged: (v) => _edit(() => _roles = v),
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
    final result = await showRoleSheet(
      context,
      index == null ? null : roles[index],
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
