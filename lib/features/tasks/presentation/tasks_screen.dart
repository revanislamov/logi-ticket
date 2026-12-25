import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../home/presentation/app_shell.dart';
import '../data/tasks_repository.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';
import 'task_card.dart';

enum _Filter { open, blocked, done }

/// Əsas ekran: açıq, bitməyən və bitmiş tapşırıqlar.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  var _filter = _Filter.open;

  /// Təcili və gecikmiş işlər yuxarıda, sonra son tarixi yaxın olan.
  static List<Task> _ordered(List<Task> tasks) {
    final now = DateTime.now();
    int rank(Task t) => t.isLate(now) ? 0 : (t.urgent ? 1 : 2);
    final far = DateTime(2100);
    return [...tasks]..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      if (byRank != 0) return byRank;
      final byDue = (a.dueAt ?? far).compareTo(b.dueAt ?? far);
      return byDue != 0 ? byDue : b.number.compareTo(a.number);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final open = ref.watch(tasksProvider(true));
    final shown = _filter == _Filter.done
        ? ref.watch(tasksProvider(false))
        : open.whenData(
            (tasks) => _filter == _Filter.open
                ? _ordered(tasks)
                : [
                    for (final t in _ordered(tasks))
                      if (t.status == TaskStatus.blocked) t,
                  ],
          );
    final count = open.value?.length ?? 0;
    final blocked =
        open.value?.where((t) => t.status == TaskStatus.blocked).length ?? 0;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSize.gutter,
            8,
            AppSize.gutter,
            20,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.homeGreeting(user?.name ?? ''),
                  style: context.text.bodyLarge!.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(l.homeCount(count), style: context.text.displayMedium),
                if (user?.canCreate ?? false) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(l.taskNew),
                    onPressed: () => context.push('/tasks/new'),
                  ),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (filter, label) in [
                      (_Filter.open, l.filterOpen(count)),
                      (_Filter.blocked, l.filterBlocked(blocked)),
                      (_Filter.done, l.filterDone),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        showCheckmark: false,
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        switch (shown) {
          AsyncValue(value: []) => SliverToBoxAdapter(
            child: CenteredNotice(
              icon: Icons.checklist,
              title: l.tasksEmptyTitle,
              body: _filter == _Filter.open
                  ? l.tasksEmptyBody
                  : l.tasksEmptyFilter,
            ),
          ),
          AsyncValue(:final value?) => SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.gutter),
            sliver: _TaskGrid(value),
          ),
          AsyncError() => SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSize.gutter),
            sliver: SliverToBoxAdapter(
              child: ErrorNotice(AppFailure.unknown.message(l)),
            ),
          ),
          _ => const SliverToBoxAdapter(child: Loading()),
        },
        const SliverToBoxAdapter(child: SizedBox(height: shellBottom)),
      ],
    );
  }
}

/// Telefonda bir, geniş ekranda iki sütun.
class _TaskGrid extends StatelessWidget {
  const _TaskGrid(this.tasks);

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, box) {
      final columns = box.crossAxisExtent >= 720 ? 2 : 1;
      return SliverList.builder(
        itemCount: (tasks.length / columns).ceil(),
        itemBuilder: (context, row) => Padding(
          padding: const EdgeInsets.only(bottom: AppSize.gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSize.gap,
            children: [
              for (var i = row * columns; i < (row + 1) * columns; i++)
                Expanded(
                  child: i < tasks.length
                      ? TaskCard(tasks[i], key: ValueKey(tasks[i].id))
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      );
    },
  );
}
