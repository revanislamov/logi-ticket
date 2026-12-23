import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/logi_theme.dart';

/// Bir həftənin günləri, seçilmiş gün qara kapsuldur.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
      selected.year,
      selected.month,
      selected.day - (selected.weekday - DateTime.monday),
    );
    final locale = Localizations.localeOf(context).languageCode;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _Day(
              date: DateTime(monday.year, monday.month, monday.day + i),
              locale: locale,
              selected: monday.weekday + i == selected.weekday,
              onTap: onSelected,
            ),
          ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final String locale;
  final bool selected;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.logi;
    final foreground = selected ? c.onSelected : c.ink;
    return Semantics(
      selected: selected,
      button: true,
      label: DateFormat.MMMMEEEEd(locale).format(date),
      excludeSemantics: true,
      // Toxunma sahəsi tam endir, aralıq yalnız görünüşdədir.
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => onTap(date),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Ink(
            height: 76,
            decoration: ShapeDecoration(
              color: selected ? c.selected : c.surface,
              shape: const StadiumBorder(),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                Text(
                  DateFormat.E(locale).format(date),
                  maxLines: 1,
                  style: context.text.labelSmall!.copyWith(color: foreground),
                ),
                Text(
                  '${date.day}',
                  style: context.text.titleLarge!.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
