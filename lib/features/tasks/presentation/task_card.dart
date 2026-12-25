import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/ticket_shape.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../users/data/users_repository.dart';
import '../domain/task.dart';
import 'task_visuals.dart';

/// İşi kim görür: işçilərin adı, qrupun adı və ya "təyin edilməyib".
String teamLabel(WidgetRef ref, AppLocalizations l, Task task) {
  if (task.assigneeIds.isNotEmpty) {
    return task.assigneeIds
        .map((uid) => ref.watch(userNameProvider(uid)))
        .join(', ');
  }
  final group = ref.watch(currentCompanyProvider)?.groupName(task.groupId);
  return group == null ? l.taskUnassigned : l.taskWholeGroup(group);
}

class TaskCard extends ConsumerWidget {
  const TaskCard(this.task, {super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final late = task.isLate(DateTime.now());
    final place = [
      task.customerName,
      task.address,
    ].where((s) => s.isNotEmpty).join(', ');
    return TicketCard(
      onTap: () => context.push('/tasks/${task.id}'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.jobType.isEmpty
                      ? '№${task.number}'
                      : '№${task.number}  ${task.jobType}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium!.copyWith(color: c.inkMuted),
                ),
              ),
              if (task.urgent && task.isOpen)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Icon(Icons.priority_high, size: 18, color: c.danger),
                    Text(
                      l.taskUrgent,
                      style: context.text.labelMedium!.copyWith(
                        color: c.danger,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Text(
            task.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleLarge,
          ),
          if (place.isNotEmpty)
            IconLine(Icons.place_outlined, place, maxLines: 2),
          IconLine(Icons.person_outline, teamLabel(ref, l, task), maxLines: 1),
        ],
      ),
      stub: Row(
        spacing: 12,
        children: [
          StatusBadge(task.status),
          Expanded(
            child: Text(
              switch (task) {
                Task(isOpen: false) => shortTime(context, task.doneAt),
                Task(dueAt: final due?) =>
                  late
                      ? l.taskLate(shortTime(context, due))
                      : l.taskDue(shortTime(context, due)),
                _ => shortTime(context, task.createdAt),
              },
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.text.labelSmall!.copyWith(
                color: late ? c.danger : c.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
