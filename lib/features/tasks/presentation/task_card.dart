import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../domain/task_category.dart';
import '../domain/task_status.dart';
import 'task_visuals.dart';

/// Tapşırıq kartı. Fon rəngi statusdan gəlir.
class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.title,
    required this.place,
    required this.category,
    required this.status,
    super.key,
  });

  final String title;
  final String place;
  final TaskCategory category;
  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final tone = context.logi.tone(status);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.container,
        borderRadius: BorderRadius.circular(LogiSize.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.text.titleLarge!.copyWith(color: tone.onContainer),
            ),
            const SizedBox(height: 6),
            Text(
              place,
              style: context.text.bodyMedium!.copyWith(color: tone.onContainer),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CategoryIcon(category, size: 32, color: tone.onContainer),
                const Spacer(),
                StatusBadge(status, inverted: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
