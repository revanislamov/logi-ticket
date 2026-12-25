import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Area Ticket işarəsi, istəyə görə adı ilə.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 40, this.withName = false});

  final double size;
  final bool withName;

  @override
  Widget build(BuildContext context) {
    final mark = SvgPicture.asset(
      'assets/brand/mark.svg',
      width: size,
      height: size,
      semanticsLabel: withName ? null : 'Area Ticket',
      excludeFromSemantics: withName,
    );
    if (!withName) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        mark,
        Flexible(
          child: Text('Area Ticket', style: context.text.headlineMedium),
        ),
      ],
    );
  }
}
