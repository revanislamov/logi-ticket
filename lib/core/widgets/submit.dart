import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../errors/app_failure.dart';

/// Göndərən ekranların ortaq hissəsi: ikinci dəfə basılmır, xəta ekranda qalır.
mixin Submitting<T extends StatefulWidget> on State<T> {
  bool busy = false;
  AppFailure? failure;

  /// Uğurlu olsa və ekran hələ açıqdırsa `true` qaytarır.
  Future<bool> submit(Future<void> Function() action) async {
    if (busy) return false;
    setState(() {
      busy = true;
      failure = null;
    });
    AppFailure? caught;
    try {
      await action();
    } on AppFailure catch (e) {
      caught = e;
    } on Exception {
      caught = AppFailure.unknown;
    }
    if (!mounted) return false;
    setState(() {
      busy = false;
      failure = caught;
    });
    return caught == null;
  }
}

/// Formanı yoxlayır, səhv varsa birinci səhv sahəyə sürüşdürür.
bool validForm(GlobalKey<FormState> form) {
  final wrong = form.currentState!.validateGranularly();
  if (wrong.isEmpty) return true;
  Scrollable.ensureVisible(
    wrong.first.context,
    alignment: .2,
    duration: const Duration(milliseconds: 200),
  );
  return false;
}

/// Geri qaytarılmayan və ya təsadüfən basıla bilən addımdan əvvəl soruşur.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String action,
  String? body,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: body == null ? null : Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

void showNote(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
