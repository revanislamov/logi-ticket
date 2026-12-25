import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class FloatingNavItem {
  const FloatingNavItem(this.icon, this.label, {this.badge = 0});

  final IconData icon;
  final String label;

  /// Oxunmamışların sayı, 0 olanda görünmür.
  final int badge;
}

/// Üzən şəffaf alt menyu, arxasından keçən siyahı bulanıq görünür. Aktiv bənd sakit limon kapsuldur və adını göstərir.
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
    final bar = Material(
      color: c.nav,
      shape: StadiumBorder(side: BorderSide(color: c.edge)),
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
                    color: i == index ? c.accentSoft : Colors.transparent,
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
                                  backgroundColor: c.accent,
                                  textColor: c.onAccent,
                                  child: Icon(
                                    item.icon,
                                    color: i == index ? c.onAccentSoft : c.ink,
                                  ),
                                ),
                                if (i == index)
                                  Flexible(
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.labelMedium!.copyWith(
                                        color: c.onAccentSoft,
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
    return ClipPath(
      clipper: const ShapeBorderClipper(shape: StadiumBorder()),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: bar,
      ),
    );
  }
}
