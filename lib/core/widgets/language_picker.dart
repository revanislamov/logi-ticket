import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/locale_provider.dart';

class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final MapEntry(:key, :value) in supportedLanguages.entries)
          ChoiceChip(
            label: Text(value),
            showCheckmark: false,
            selected: key == current,
            onSelected: (_) => ref.read(localeProvider.notifier).change(key),
          ),
      ],
    );
  }
}
