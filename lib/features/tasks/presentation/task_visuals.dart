import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/task_status.dart';

extension TaskStatusVisuals on TaskStatus {
  IconData get icon => switch (this) {
    TaskStatus.fresh => Icons.inbox_outlined,
    TaskStatus.onWay => Icons.directions_car_outlined,
    TaskStatus.inProgress => Icons.build_outlined,
    TaskStatus.done => Icons.check_circle_outline,
    TaskStatus.blocked => Icons.pause_circle_outline,
  };

  String label(AppLocalizations l) => switch (this) {
    TaskStatus.fresh => l.statusNew,
    TaskStatus.onWay => l.statusOnWay,
    TaskStatus.inProgress => l.statusInProgress,
    TaskStatus.done => l.statusDone,
    TaskStatus.blocked => l.statusBlocked,
  };
}

/// Status həmişə rəng, ikon və mətnlə birlikdə göstərilir.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final tone = context.colors.tone(status);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tone.container,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 7, 14, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(status.icon, size: 18, color: tone.onContainer),
            Text(
              status.label(AppLocalizations.of(context)),
              style: context.text.labelMedium!.copyWith(
                color: tone.onContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kiçik ikon və mətn: ünvan, müştəri, vaxt.
class IconLine extends StatelessWidget {
  const IconLine(this.icon, this.text, {this.color, this.maxLines, super.key});

  final IconData icon;
  final String text;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.inkMuted;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 18, color: tint),
        ),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: context.text.bodyMedium!.copyWith(color: tint),
          ),
        ),
      ],
    );
  }
}
