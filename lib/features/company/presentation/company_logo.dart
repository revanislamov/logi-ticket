import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_mark.dart';
import '../data/company_repository.dart';

/// Şirkətin loqosu, qoyulmayıbsa Area Ticket işarəsi.
class CompanyLogo extends ConsumerWidget {
  const CompanyLogo({required this.companyId, this.size = 44, super.key});

  final String companyId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logo = ref.watch(companyLogoProvider(companyId)).value;
    if (logo == null) return AppMark(size: size);
    // Loqoların çoxu ağ fon üçün çəkilir, tünd fonda itməsin.
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 4),
      child: ColoredBox(
        color: context.colors.ink,
        child: Image.memory(
          logo,
          width: size,
          height: size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => AppMark(size: size),
        ),
      ),
    );
  }
}
