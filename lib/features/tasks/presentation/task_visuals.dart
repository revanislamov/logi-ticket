import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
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

/// Tapşırıq silinib, başqasına verilib və ya internet yoxdur.
class TaskMissing extends StatelessWidget {
  const TaskMissing({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PageFrame(
      title: '',
      fallback: '/',
      child: CenteredNotice(
        icon: Icons.search_off,
        title: l.taskMissingTitle,
        body: l.taskMissingBody,
      ),
    );
  }
}

/// Kiçik ikon və mətn: ünvan, müştəri, vaxt.
class IconLine extends StatelessWidget {
  const IconLine(
    this.icon,
    this.text, {
    this.color,
    this.maxLines,
    this.shrink = false,
    super.key,
  });

  final IconData icon;
  final String text;
  final Color? color;
  final int? maxLines;

  /// Yalnız mətn qədər yer tutur (mesaj qutusunda).
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.inkMuted;
    return Row(
      mainAxisSize: shrink ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 18, color: tint),
        ),
        Flexible(
          fit: shrink ? FlexFit.loose : FlexFit.tight,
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
