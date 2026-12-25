import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Ekranın fonu: qaranlıqda iki zəif işıq. Şəffaf kartların arxasında görünür.
class Backdrop extends StatelessWidget {
  const Backdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget glow(Color color, Alignment center, Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: center,
          radius: 1.3,
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
      child: child,
    );
    return glow(
      c.glowWarm,
      const Alignment(-.9, -1),
      glow(c.glowCool, const Alignment(1, .7), SizedBox.expand(child: child)),
    );
  }
}
