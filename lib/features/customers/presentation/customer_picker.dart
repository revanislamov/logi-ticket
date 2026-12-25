import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../data/customers_repository.dart';
import '../domain/customer.dart';

/// Tapşırıq üçün bazadan müştəri seçmək.
Future<Customer?> showCustomerPicker(BuildContext context) =>
    showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _Picker(),
    );

class _Picker extends ConsumerStatefulWidget {
  const _Picker();

  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(customersProvider);
    final found = [
      for (final c in all.value ?? const <Customer>[])
        if (c.matches(_query)) c,
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: .85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            TextField(
              autofocus: true,
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                labelText: l.search,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            Expanded(
              child: found.isEmpty
                  ? Center(
                      child: all.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              all.hasError
                                  ? AppFailure.ofRead(all.error!).message(l)
                                  : _query.trim().isEmpty
                                  ? l.customersEmpty
                                  : l.searchEmpty,
                              style: context.text.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                    )
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (context, i) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          found[i].name,
                          style: context.text.titleMedium,
                        ),
                        subtitle: Text(
                          [
                            found[i].phone,
                            found[i].address,
                          ].where((s) => s.isNotEmpty).join('\n'),
                          style: context.text.bodyMedium,
                        ),
                        onTap: () => Navigator.of(context).pop(found[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
