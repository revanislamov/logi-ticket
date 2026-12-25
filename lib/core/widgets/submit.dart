import 'package:material_ui/material_ui.dart';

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
    }
    if (!mounted) return false;
    setState(() {
      busy = false;
      failure = caught;
    });
    return caught == null;
  }
}

void showNote(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
