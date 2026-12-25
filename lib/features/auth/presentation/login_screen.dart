import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_mark.dart';
import '../../../core/widgets/backdrop.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/language_picker.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'forgot_password_sheet.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({this.admin = false, super.key});

  final bool admin;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with Submitting {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Uğurlu girişdə router özü əsas ekrana keçirir.
  Future<void> _submit() async {
    if (busy || !validForm(_form)) return;
    await submit(
      () => ref
          .read(authRepositoryProvider)
          .signIn(_username.text, _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AppMark(size: 52, withName: true),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          widget.admin ? l.adminTitle : l.loginTitle,
                          style: context.text.displayMedium,
                        ),
                        if (failure case final failure?)
                          ErrorNotice(failure.message(l)),
                        TextFormField(
                          controller: _username,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [AutofillHints.username],
                          style: context.text.bodyLarge,
                          decoration: InputDecoration(
                            labelText: l.fieldUsername,
                            helperText: widget.admin
                                ? null
                                : l.loginUsernameHint,
                          ),
                          validator: (v) => Validators.required(l, v),
                        ),
                        PasswordField(
                          controller: _password,
                          label: l.fieldPassword,
                          autofillHints: const [AutofillHints.password],
                          validator: (v) =>
                              (v ?? '').isEmpty ? l.fieldPasswordEmpty : null,
                          onSubmitted: _submit,
                        ),
                        BusyButton(
                          label: l.loginAction,
                          busy: busy,
                          onPressed: _submit,
                        ),
                        if (!widget.admin) ...[
                          TextButton(
                            onPressed: () =>
                                showForgotPassword(context, _username.text),
                            child: Text(l.loginForgot),
                          ),
                          Text(
                            l.loginHelp,
                            style: context.text.bodyMedium!.copyWith(
                              color: context.colors.inkMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const LanguagePicker(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
