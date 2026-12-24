import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/logi_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/logi_logo.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../data/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _busy = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    AppFailure? failure;
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(_email.text, _password.text);
    } on AppFailure catch (e) {
      failure = e;
    }
    // Uğurlu girişdə router özü əsas ekrana keçirir.
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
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
                        child: LogiLogo(height: 56),
                      ),
                      const SizedBox(height: 12),
                      Text(l.loginTitle, style: context.text.displayMedium),
                      if (_failure case final failure?)
                        ErrorNotice(failure.message(l)),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.username],
                        style: context.text.bodyLarge,
                        decoration: InputDecoration(labelText: l.fieldEmail),
                        validator: (v) => Validators.email(l, v),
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
                        busy: _busy,
                        onPressed: _submit,
                      ),
                      Text(l.loginHelp, style: context.text.bodyMedium),
                    ],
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
