import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FloatingNavItem {
  const FloatingNavItem(this.icon, this.label, {this.badge = 0});

  final IconData icon;
  final String label;

  /// Oxunmamışların sayı, 0 olanda görünmür.
  final int badge;
}

/// Üzən alt menyu. Aktiv bənd limon kapsuldur və adını göstərir.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    required this.items,
    required this.index,
    required this.onSelected,
    super.key,
  });

  final List<FloatingNavItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    return Material(
      color: c.surfaceHigh,
      elevation: 6,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            for (final (i, item) in items.indexed)
              Flexible(
                flex: i == index ? 1 : 0,
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: item.badge > 0
                      ? '${item.label}, ${item.badge}'
                      : item.label,
                  excludeSemantics: true,
                  child: Material(
                    color: i == index ? c.accent : c.surfaceHigh,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelected(i),
                      child: AnimatedSize(
                        duration: duration,
                        curve: Curves.easeOut,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: AppSize.touch,
                            minHeight: AppSize.touch,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: i == index ? 20 : 0,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 8,
                              children: [
                                Badge.count(
                                  count: item.badge,
                                  isLabelVisible: item.badge > 0,
                                  backgroundColor: i == index
                                      ? c.onAccent
                                      : c.accent,
                                  textColor: i == index ? c.accent : c.onAccent,
                                  child: Icon(
                                    item.icon,
                                    color: i == index ? c.onAccent : c.ink,
                                  ),
                                ),
                                if (i == index)
                                  Flexible(
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.labelMedium!.copyWith(
                                        color: c.onAccent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
