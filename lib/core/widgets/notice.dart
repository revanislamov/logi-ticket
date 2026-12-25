import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Forma daxilində xəta mesajı. Ekran oxuyucusu dərhal səsləndirir.
class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.ink, width: 2),
        borderRadius: BorderRadius.circular(AppSize.fieldRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 12,
          children: [
            const Icon(Icons.error_outline),
            Expanded(child: Text(message, style: context.text.bodyLarge)),
          ],
        ),
      ),
    ),
  );
}

/// Ortada ikon və mətn: boş siyahı, giriş yoxdur və s.
class CenteredNotice extends StatelessWidget {
  const CenteredNotice({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(icon, size: 48),
            Text(
              title,
              style: context.text.headlineMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              body,
              style: context.text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (action != null)
              Padding(padding: const EdgeInsets.only(top: 12), child: action),
          ],
        ),
      ),
    ),
  );
}
