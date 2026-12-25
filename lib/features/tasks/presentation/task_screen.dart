import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/notice.dart';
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
            ? _Steps(value)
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
        SelectionArea(child: Text(task.text, style: context.text.titleLarge)),
        const SizedBox(height: 20),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              if (task.jobType.isNotEmpty)
                _Fact(l.fieldJobType, Text(task.jobType)),
              if (task.customerName.isNotEmpty)
                _Fact(l.fieldCustomer, Text(task.customerName)),
              _Fact(l.fieldAssignees, Text(teamLabel(ref, l, task))),
              if (task.dueAt case final due?)
                _Fact(
                  l.fieldDue,
                  Text(
                    shortTime(context, due),
                    style: late ? TextStyle(color: c.danger) : null,
                  ),
                ),
              _Fact(
                l.fieldCreatedBy,
                Text(
                  '${ref.watch(userNameProvider(task.createdBy))}, '
                  '${shortTime(context, task.createdAt)}',
                ),
              ),
            ],
          ),
        ),
        if (task.phone.isNotEmpty || task.address.isNotEmpty) ...[
          const SizedBox(height: AppSize.gap),
          if (task.address.isNotEmpty)
            _Link(
              icon: Icons.map_outlined,
              title: task.address,
              hint: l.openMap,
              uri: Uri.https('www.google.com', '/maps/search/', {
                'api': '1',
                'query': task.address,
              }),
            ),
          if (task.phone.isNotEmpty)
            _Link(
              icon: Icons.call_outlined,
              title: task.phone,
              hint: l.callCustomer,
              uri: Uri(
                scheme: 'tel',
                path: task.phone.replaceAll(RegExp(r'[^\d+]'), ''),
              ),
            ),
        ],
        const SizedBox(height: AppSize.section),
        Text(l.taskHistory, style: context.text.headlineMedium),
        const SizedBox(height: 16),
        for (final (i, event) in events.indexed)
          _EventRow(task.id, event, last: i == events.length - 1),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(
        label,
        style: context.text.labelSmall!.copyWith(
          color: context.colors.inkMuted,
        ),
      ),
      DefaultTextStyle.merge(style: context.text.titleMedium, child: value),
    ],
  );
}

class _Link extends StatelessWidget {
  const _Link({
    required this.icon,
    required this.title,
    required this.hint,
    required this.uri,
  });

  final IconData icon;
  final String title;
  final String hint;
  final Uri uri;

  Future<void> _open(BuildContext context) async {
    final failed = AppLocalizations.of(context).errorCannotOpen;
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened && context.mounted) showNote(context, failed);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      onTap: () => _open(context),
      child: Row(
        spacing: 14,
        children: [
          Icon(icon, color: context.colors.accent),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                Text(
                  hint,
                  style: context.text.bodyMedium!.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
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
  const _Steps(this.task);

  final Task task;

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

  Widget _primary(TaskStatus next, String label) =>
      BusyButton(label: label, busy: busy, onPressed: () => _go(next));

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
        _primary(TaskStatus.inProgress, l.actionStart),
      ),
      TaskStatus.inProgress => (
        _notDone(l),
        FilledButton(
          onPressed: () => unawaited(_close(TaskStatus.done)),
          child: Text(l.actionFinish),
        ),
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
