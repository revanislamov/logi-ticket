import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../users/data/users_repository.dart';

/// "Parolu unutdum": yeni parol üçün sorğu göndərir, parolu özü dəyişmir.
Future<void> showForgotPassword(BuildContext context, String username) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ForgotPasswordSheet(username),
  );
  if (sent == true && context.mounted) {
    showNote(context, AppLocalizations.of(context).forgotSent);
  }
}

class _ForgotPasswordSheet extends ConsumerStatefulWidget {
  const _ForgotPasswordSheet(this.username);

  final String username;

  @override
  ConsumerState<_ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<_ForgotPasswordSheet>
    with Submitting {
  final _form = GlobalKey<FormState>();
  late final _username = TextEditingController(text: widget.username.trim());

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (busy || !validForm(_form)) return;
    final sent = await submit(
      () => ref.read(usersRepositoryProvider).askPasswordReset(_username.text),
    );
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
            spacing: 16,
            children: [
              Text(l.forgotTitle, style: context.text.headlineMedium),
              Text(l.forgotBody, style: context.text.bodyLarge),
              TextFormField(
                controller: _username,
                autocorrect: false,
                enableSuggestions: false,
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  labelText: l.fieldUsername,
                  helperText: l.loginUsernameHint,
                ),
                validator: (v) => Validators.fullLogin(l, v),
                onFieldSubmitted: (_) => _send(),
              ),
              if (failure case final failure?) ErrorNotice(failure.message(l)),
              BusyButton(label: l.forgotSend, busy: busy, onPressed: _send),
            ],
          ),
        ),
      ),
    );
  }
}
