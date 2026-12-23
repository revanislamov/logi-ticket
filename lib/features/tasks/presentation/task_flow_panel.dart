import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/task_status.dart';
import 'task_visuals.dart';

/// Cari status və növbəti addımın iri düyməsi.
class TaskFlowPanel extends StatelessWidget {
  const TaskFlowPanel({
    required this.status,
    required this.onChanged,
    super.key,
  });

  final TaskStatus status;
  final ValueChanged<TaskStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    Widget primary(TaskStatus next, String label) => FilledButton.icon(
      onPressed: () => onChanged(next),
      icon: Icon(next.icon),
      label: Text(label),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.logi.surface,
        borderRadius: BorderRadius.circular(LogiSize.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(status),
            ),
            switch (status) {
              TaskStatus.fresh => primary(
                TaskStatus.onWay,
                l.actionLeaveOffice,
              ),
              TaskStatus.onWay => primary(TaskStatus.inProgress, l.actionStart),
              TaskStatus.inProgress => Row(
                spacing: LogiSize.gap,
                children: [
                  Expanded(child: primary(TaskStatus.done, l.actionFinish)),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => onChanged(TaskStatus.blocked),
                      icon: Icon(TaskStatus.blocked.icon),
                      label: Text(l.actionBlock),
                    ),
                  ),
                ],
              ),
              TaskStatus.done || TaskStatus.blocked => OutlinedButton(
                onPressed: () => onChanged(TaskStatus.fresh),
                child: Text(l.actionReset),
              ),
            },
          ],
        ),
      ),
    );
  }
}
