import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/open_link.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../inbox/data/inbox_repository.dart';
import '../../inbox/presentation/mark_read.dart';
import '../../users/data/users_repository.dart';
import '../data/tasks_repository.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';
import 'arrival_sheet.dart';
import 'note_sheet.dart';
import 'task_card.dart';
import 'task_visuals.dart';

class TaskScreen extends ConsumerWidget {
  const TaskScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final task = ref.watch(taskProvider(id));
    if (user == null || (task.isLoading && !task.hasValue)) {
      return PageFrame(title: '', fallback: '/', child: const Loading());
    }
    final value = task.value;
    // İş başqasına veriləndə server oxumağa icazə vermir.
    if (value == null) {
      return const TaskMissing();
    }
    final unread = ref.watch(unreadChatsProvider)[id] ?? 0;
    final canWork = value.canWork(user);
    return MarkRead(
      noticeId: 'task_$id',
      child: PageFrame(
        title: '№${value.number}',
        fallback: '/',
        actions: [
          if (value.isOpen && value.canEdit(user))
            IconButton(
              tooltip: l.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/tasks/$id/edit'),
            ),
          IconButton(
            tooltip: l.navChat,
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.chat_bubble_outline),
            ),
            onPressed: () => context.push('/chat/$id'),
          ),
        ],
        bottom: canWork && value.isOpen
            ? _Steps(value, own: value.isFor(user))
            : (!value.isOpen && value.canEdit(user) ? _SendBack(value) : null),
        child: _Details(value),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final late = task.isLate(DateTime.now());
    final events = ref.watch(taskEventsProvider(task.id)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(task.status),
            if (task.urgent)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Icon(Icons.priority_high, size: 18, color: c.danger),
                  Text(
                    l.taskUrgent,
                    style: context.text.labelMedium!.copyWith(color: c.danger),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 16),
        SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(task.text, style: context.text.titleSmall),
              const SizedBox(height: 20),
              for (final (label, value) in [
                (l.fieldDue, shortTime(context, task.dueAt)),
                (l.fieldCustomer, task.customerName),
                (l.fieldAddress, task.address),
                (l.fieldPhone, task.phone),
                (l.fieldJobType, task.jobType),
                (
                  l.fieldAssignees,
                  onlyMine(ref, task) ? '' : teamLabel(ref, l, task),
                ),
              ])
                if (value.isNotEmpty)
                  _Fact(
                    label,
                    value,
                    color: late && label == l.fieldDue ? c.danger : null,
                  ),
            ],
          ),
        ),
        if (task.phone.isNotEmpty || task.address.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            spacing: AppSize.gap,
            children: [
              if (task.address.isNotEmpty)
                _Link(
                  icon: Icons.map_outlined,
                  label: l.openMap,
                  uri: Uri.https('www.google.com', '/maps/search/', {
                    'api': '1',
                    'query': task.address,
                  }),
                ),
              if (task.phone.isNotEmpty)
                _Link(
                  icon: Icons.call_outlined,
                  label: l.callCustomer,
                  uri: Uri(
                    scheme: 'tel',
                    path: task.phone.replaceAll(RegExp(r'[^\d+]'), ''),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSize.section),
        Text(l.taskHistory, style: context.text.titleLarge),
        const SizedBox(height: 16),
        for (final (i, event) in events.indexed)
          _EventRow(task.id, event, last: i == events.length - 1),
      ],
    );
  }
}

/// Bir sətir məlumat: solda adı, sağda özü.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.inkMuted,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: context.text.bodyMedium!.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

class _Link extends StatelessWidget {
  const _Link({required this.icon, required this.label, required this.uri});

  final IconData icon;
  final String label;
  final Uri uri;

  @override
  Widget build(BuildContext context) => Expanded(
    child: OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, AppSize.touch),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: context.text.labelMedium,
        iconSize: 22,
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: () => openLink(context, uri),
    ),
  );
}

class _EventRow extends ConsumerWidget {
  const _EventRow(this.taskId, this.event, {required this.last});

  final String taskId;
  final TaskEvent event;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final status = TaskStatus.values
        .where((s) => s.name == event.type)
        .firstOrNull;
    final (icon, label) = switch (event.type) {
      'created' => (Icons.add, l.eventCreated),
      'updated' => (Icons.edit_outlined, l.eventUpdated),
      'returned' => (Icons.undo, l.eventReturned),
      _ => (status?.icon ?? Icons.circle_outlined, status?.label(l) ?? ''),
    };
    final tone = status == null ? null : c.tone(status);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: tone?.container ?? c.surfaceHigh,
                child: Icon(icon, size: 18, color: tone?.onContainer ?? c.ink),
              ),
              if (!last) Expanded(child: VerticalDivider(color: c.divider)),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(label, style: context.text.titleMedium),
                  Text(
                    '${ref.watch(userNameProvider(event.by))}, '
                    '${shortTime(context, event.at)}',
                    style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
                  ),
                  if (event.note.isNotEmpty)
                    Text(event.note, style: context.text.bodyLarge),
                  if (event.photoIds.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final id in event.photoIds) _Photo(taskId, id),
                        ],
                      ),
                    ),
                  if (event.location case final location?)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(right: 12),
                      ),
                      icon: const Icon(Icons.place_outlined),
                      label: Text(l.eventLocation(location.accuracy.round())),
                      onPressed: () => openLink(context, location.mapUri),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Photo extends ConsumerWidget {
  const _Photo(this.taskId, this.photoId);

  final String taskId;
  final String photoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(
      taskPhotoProvider((taskId: taskId, photoId: photoId)),
    );
    if (photo.value case final bytes?) return PhotoThumb(bytes);
    return SizedBox.square(
      dimension: 104,
      child: Center(
        child: photo.isLoading
            ? const CircularProgressIndicator()
            : Icon(
                Icons.broken_image_outlined,
                semanticLabel: AppLocalizations.of(context).errorOffline,
              ),
      ),
    );
  }
}

/// Növbəti addımın iri düyməsi.
class _Steps extends ConsumerStatefulWidget {
  const _Steps(this.task, {required this.own});

  final Task task;

  /// Rəhbər başqasının işini də irəli apara bilir, amma düymə parlaq deyil.
  final bool own;

  @override
  ConsumerState<_Steps> createState() => _StepsState();
}

class _StepsState extends ConsumerState<_Steps> with Submitting {
  Future<void> _go(TaskStatus next) async {
    final l = AppLocalizations.of(context);
    final ok = await submit(
      () => ref.read(tasksRepositoryProvider).setStatus(widget.task.id, next),
    );
    if (!ok && mounted) {
      showNote(context, (failure ?? AppFailure.unknown).message(l));
    }
  }

  Future<void> _close(TaskStatus next) {
    final l = AppLocalizations.of(context);
    final done = next == TaskStatus.done;
    return showNoteSheet(
      context,
      title: done ? l.finishTitle : l.blockTitle,
      label: done ? l.finishNote : l.blockReason,
      action: done ? l.finishSend : l.blockSend,
      noteRequired: !done,
      withPhotos: true,
      onSubmit: (note, photos) => ref
          .read(tasksRepositoryProvider)
          .setStatus(widget.task.id, next, note: note, photos: photos),
    );
  }

  Future<void> _start() => showArrivalSheet(
    context,
    onSubmit: (photos, location) => ref
        .read(tasksRepositoryProvider)
        .setStatus(
          widget.task.id,
          TaskStatus.inProgress,
          photos: photos,
          location: location,
        ),
  );

  Widget _primary(TaskStatus next, String label) => widget.own
      ? BusyButton(label: label, busy: busy, onPressed: () => _go(next))
      : _open(label, busy ? null : () => _go(next));

  Widget _open(String label, VoidCallback? onPressed) => widget.own
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton(onPressed: onPressed, child: Text(label));

  Widget _notDone(AppLocalizations l) => OutlinedButton(
    onPressed: busy ? null : () => unawaited(_close(TaskStatus.blocked)),
    child: Text(l.actionBlock),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (secondary, primary) = switch (widget.task.status) {
      TaskStatus.fresh => (
        null,
        _primary(TaskStatus.onWay, l.actionLeaveOffice),
      ),
      TaskStatus.onWay => (
        _notDone(l),
        _open(l.actionStart, () => unawaited(_start())),
      ),
      TaskStatus.inProgress => (
        _notDone(l),
        _open(l.actionFinish, () => unawaited(_close(TaskStatus.done))),
      ),
      TaskStatus.blocked => (
        null,
        _primary(TaskStatus.inProgress, l.actionResume),
      ),
      TaskStatus.done => (null, const SizedBox.shrink()),
    };
    if (secondary == null) {
      return SizedBox(width: double.infinity, child: primary);
    }
    return Row(
      spacing: AppSize.gap,
      children: [
        Expanded(child: secondary),
        Expanded(child: primary),
      ],
    );
  }
}

class _SendBack extends ConsumerWidget {
  const _SendBack(this.task);

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.undo),
        label: Text(l.actionReturn),
        onPressed: () => unawaited(
          showNoteSheet(
            context,
            title: l.returnTitle,
            label: l.returnReason,
            action: l.actionReturn,
            noteRequired: true,
            withPhotos: false,
            onSubmit: (note, _) =>
                ref.read(tasksRepositoryProvider).sendBack(task.id, note),
          ),
        ),
      ),
    );
  }
}
