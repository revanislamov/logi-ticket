import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Logi Group loqosu. Açıq fonda yazı tünd, tünd fonda ağdır.
class LogiLogo extends StatelessWidget {
  const LogiLogo({super.key, this.height = 40});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? 'assets/brand/logo_on_dark.png' : 'assets/brand/logo_on_light.png',
      height: height,
      filterQuality: FilterQuality.medium,
      semanticLabel: AppLocalizations.of(context).companyName,
    );
  }
}
