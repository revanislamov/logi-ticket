import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

String _lang(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Bu gün yalnız saat, bu il gün və ay, köhnə tarixdə il də yazılır.
String shortTime(BuildContext context, DateTime? time) {
  if (time == null) return '';
  final now = DateTime.now(), lang = _lang(context);
  final hour = DateFormat.Hm(lang).format(time);
  if (DateUtils.isSameDay(now, time)) return hour;
  return time.year == now.year
      ? '${DateFormat.MMMd(lang).format(time)}, $hour'
      : DateFormat.yMMMd(lang).format(time);
}

String monthName(BuildContext context, DateTime month) =>
    DateFormat.yMMMM(_lang(context)).format(month);

String duration(AppLocalizations l, int? minutes) => switch (minutes) {
  null => '—',
  < 60 => l.minutes(minutes),
  _ => l.hoursMinutes(minutes ~/ 60, minutes % 60),
};
