import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/task_category.dart';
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

extension TaskCategoryVisuals on TaskCategory {
  String get asset => switch (this) {
    TaskCategory.fireSystem => 'assets/icons/fire_system.svg',
    TaskCategory.camera => 'assets/icons/camera.svg',
    TaskCategory.cable => 'assets/icons/cable.svg',
    TaskCategory.server => 'assets/icons/server.svg',
    TaskCategory.network => 'assets/icons/network.svg',
    TaskCategory.checkup => 'assets/icons/checkup.svg',
  };

  String label(AppLocalizations l) => switch (this) {
    TaskCategory.fireSystem => l.categoryFire,
    TaskCategory.camera => l.categoryCamera,
    TaskCategory.cable => l.categoryCable,
    TaskCategory.server => l.categoryServer,
    TaskCategory.network => l.categoryNetwork,
    TaskCategory.checkup => l.categoryCheckup,
  };
}

/// Xüsusi SVG ikon, rəngi theme-dən gəlir.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.category, {super.key, this.size = 28, this.color});

  final TaskCategory category;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    category.asset,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color ?? context.logi.ink, BlendMode.srcIn),
    semanticsLabel: category.label(AppLocalizations.of(context)),
  );
}

/// Status həmişə rəng, ikon və mətnlə birlikdə göstərilir.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key, this.inverted = false});

  final TaskStatus status;

  /// Status rəngli kartın üstündə olanda rənglər tərsinə çevrilir.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final tone = context.logi.tone(status);
    final background = inverted ? tone.onContainer : tone.container;
    final foreground = inverted ? tone.container : tone.onContainer;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(status.icon, size: 20, color: foreground),
            Text(
              status.label(AppLocalizations.of(context)),
              style: context.text.labelMedium!.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
