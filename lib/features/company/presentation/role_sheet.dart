import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/company.dart';

/// Yeni rol və ya mövcud rolun redaktəsi. İmtinada `null`.
Future<RoleResult?> showRoleSheet(BuildContext context, CompanyRole? role) =>
    showModalBottomSheet<RoleResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _RoleSheet(role),
    );

/// `role == null` rolun silinməsidir.
class RoleResult {
  const RoleResult(this.role);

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
                        ? context.colors.accentSoft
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
                                ? context.colors.onAccentSoft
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
                    RoleResult(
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
                      Navigator.of(context).pop(const RoleResult(null)),
                  child: Text(l.roleDelete),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
