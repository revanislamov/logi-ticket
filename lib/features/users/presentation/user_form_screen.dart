import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/logi_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/domain/user_role.dart';
import '../data/users_repository.dart';

/// Mövcud işçini siyahıdan tapıb formanı açır.
class EditUserScreen extends ConsumerWidget {
  const EditUserScreen({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider).value;
    if (users == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = users.where((u) => u.uid == uid).firstOrNull;
    if (user == null) {
      final l = AppLocalizations.of(context);
      return Scaffold(
        body: CenteredNotice(
          icon: Icons.person_off_outlined,
          title: l.userNotFoundTitle,
          body: l.userNotFoundBody,
          action: OutlinedButton(
            onPressed: () => context.go('/users'),
            child: Text(l.usersTitle),
          ),
        ),
      );
    }
    return UserFormScreen(key: ValueKey(uid), user: user);
  }
}

/// Yeni işçi (`user == null`) və ya mövcud işçinin redaktəsi.
class UserFormScreen extends ConsumerStatefulWidget {
  const UserFormScreen({this.user, super.key});

  final AppUser? user;

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  final _email = TextEditingController();
  final _password = TextEditingController();
  late var _role = widget.user?.role ?? UserRole.technician;
  late var _active = widget.user?.active ?? true;
  var _busy = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(usersRepositoryProvider);
    final user = widget.user;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      if (user == null) {
        await repository.createUser(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          role: _role,
        );
      } else {
        await repository.updateUser(
          user.uid,
          name: _name.text.trim(),
          role: _role,
          active: _active,
        );
        if (_password.text.isNotEmpty) {
          await repository.setPassword(user.uid, _password.text);
        }
      }
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failure = e;
      });
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(user == null ? l.userCreated : l.userSaved)),
    );
    context.canPop() ? context.pop() : context.go('/users');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = widget.user;
    // Müdir öz rolunu ala və öz hesabını bağlaya bilməz.
    final isSelf =
        user != null && user.uid == ref.watch(currentUserProvider)?.uid;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              // ListView ekrandan çıxan sahəni silir və o yoxlanmır, ona görə Column.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  LogiSize.gutter,
                  12,
                  LogiSize.gutter,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: IconButton(
                        tooltip: l.back,
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go('/users'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user == null ? l.userNewTitle : user.name,
                      style: context.text.displayMedium,
                    ),
                    if (user != null) ...[
                      const SizedBox(height: 4),
                      Text(user.email, style: context.text.bodyLarge),
                    ],
                    const SizedBox(height: 24),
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
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        style: context.text.bodyLarge,
                        decoration: InputDecoration(labelText: l.fieldEmail),
                        validator: (v) => Validators.email(l, v),
                      ),
                    ],
                    const SizedBox(height: 16),
                    PasswordField(
                      controller: _password,
                      label: user == null
                          ? l.fieldFirstPassword
                          : l.fieldNewPassword,
                      helper: user == null
                          ? l.fieldPasswordHelper
                          : l.fieldNewPasswordHelper,
                      validator: (v) => user != null && (v ?? '').isEmpty
                          ? null
                          : Validators.password(l, v),
                    ),
                    if (!isSelf) ...[
                      const SizedBox(height: 28),
                      Text(l.fieldRole, style: context.text.headlineMedium),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final role in UserRole.values)
                            ChoiceChip(
                              label: Text(role.label(l)),
                              selected: _role == role,
                              onSelected: (_) => setState(() => _role = role),
                            ),
                        ],
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            l.userActive,
                            style: context.text.titleMedium,
                          ),
                          subtitle: Text(
                            l.userActiveHelp,
                            style: context.text.bodyMedium,
                          ),
                          value: _active,
                          onChanged: (v) => setState(() => _active = v),
                        ),
                      ],
                    ],
                    const SizedBox(height: 28),
                    if (_failure case final failure?) ...[
                      ErrorNotice(failure.message(l)),
                      const SizedBox(height: 16),
                    ],
                    BusyButton(
                      label: user == null
                          ? l.userCreateAction
                          : l.userSaveAction,
                      busy: _busy,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
