import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import 'submit.dart';

/// Xəritə, zəng və s. başqa proqramda açılır. Alınmasa, istifadəçi bilir.
Future<void> openLink(BuildContext context, Uri uri) async {
  final failed = AppLocalizations.of(context).errorCannotOpen;
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    opened = false;
  }
  if (!opened && context.mounted) showNote(context, failed);
}
