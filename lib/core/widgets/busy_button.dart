import 'package:material_ui/material_ui.dart';

/// Əsas düymə. İş gedəndə fırlanan göstərici çıxır və ikinci dəfə basılmır.
class BusyButton extends StatelessWidget {
  const BusyButton({
    required this.label,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? Semantics(
            label: label,
            child: const SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          )
        : Text(label),
  );
}
