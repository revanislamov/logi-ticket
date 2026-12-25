import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/presentation/task_card.dart';
import '../../tasks/presentation/task_visuals.dart';
import '../data/customers_repository.dart';
import '../domain/customer.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final customers = ref.watch(customersProvider);
    return PageFrame(
      title: l.customersTitle,
      fallback: '/menu',
      actions: [
        IconButton(
          tooltip: l.customerNew,
          icon: const Icon(Icons.add),
          style: IconButton.styleFrom(
            backgroundColor: context.colors.accent,
            foregroundColor: context.colors.onAccent,
          ),
          onPressed: () => context.push('/customers/new'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSize.gap,
        children: [
          TextField(
            style: context.text.bodyLarge,
            decoration: InputDecoration(
              labelText: l.search,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          ...switch (customers) {
            AsyncValue(value: []) => [
              CenteredNotice(
                icon: Icons.contacts_outlined,
                title: l.customersTitle,
                body: l.customersEmpty,
              ),
            ],
            AsyncValue(:final value?) => [
              if (!value.any((c) => c.matches(_query)))
                Text(l.searchEmpty, style: context.text.bodyLarge),
              for (final c in value)
                if (c.matches(_query))
                  Panel(
                    onTap: () => context.push('/customers/${c.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(c.name, style: context.text.titleLarge),
                        if (c.phone.isNotEmpty)
                          IconLine(Icons.call_outlined, c.phone),
                        if (c.address.isNotEmpty)
                          IconLine(Icons.place_outlined, c.address),
                      ],
                    ),
                  ),
            ],
            AsyncError() => [ErrorNotice(AppFailure.unknown.message(l))],
            _ => const [Loading()],
          },
        ],
      ),
    );
  }
}

/// Müştərinin məlumatı və keçmiş işləri. `id == null` yeni müştəridir.
class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({this.id, super.key});

  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final id = this.id;
    if (id == null) {
      return PageFrame(
        title: l.customerNew,
        fallback: '/customers',
        child: const _CustomerForm(null),
      );
    }
    final loaded = ref.watch(customersProvider);
    final customers = loaded.value;
    final customer = customers?.where((c) => c.id == id).firstOrNull;
    final tasks = ref.watch(customerTasksProvider(id));
    return PageFrame(
      title: customer?.name ?? '',
      fallback: '/customers',
      child: customer == null
          ? (loaded.hasError
                ? ErrorNotice(AppFailure.ofRead(loaded.error!).message(l))
                : customers == null
                ? const Loading()
                : CenteredNotice(
                    icon: Icons.search_off,
                    title: l.customerMissing,
                    body: '',
                  ))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSize.gap,
              children: [
                _CustomerForm(customer, key: ValueKey(id)),
                const SizedBox(height: 16),
                Text(l.customerTasks, style: context.text.headlineMedium),
                ...switch (tasks) {
                  AsyncValue(value: []) => [
                    Text(l.tasksEmptyTitle, style: context.text.bodyLarge),
                  ],
                  AsyncValue(:final value?) => [
                    for (final t in value) TaskCard(t),
                  ],
                  AsyncError(:final error) => [
                    ErrorNotice(AppFailure.ofRead(error).message(l)),
                  ],
                  _ => const [Loading()],
                },
              ],
            ),
    );
  }
}

class _CustomerForm extends ConsumerStatefulWidget {
  const _CustomerForm(this.customer, {super.key});

  final Customer? customer;

  @override
  ConsumerState<_CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends ConsumerState<_CustomerForm> with Submitting {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _address = TextEditingController(text: widget.customer?.address);
  late final _note = TextEditingController(text: widget.customer?.note);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (busy || !validForm(_form)) return;
    final l = AppLocalizations.of(context);
    final saved = await submit(
      () => ref
          .read(customersRepositoryProvider)
          .save(
            id: widget.customer?.id,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
            note: _note.text.trim(),
          ),
    );
    if (!saved || !mounted) return;
    showNote(context, l.saved);
    if (widget.customer == null) PageFrame.leave(context, '/customers');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(
      TextEditingController controller,
      String label,
      int max, {
      TextInputType? type,
      FormFieldValidator<String>? validator,
    }) => TextFormField(
      controller: controller,
      maxLength: max,
      maxLines: type == null ? null : 1,
      keyboardType: type,
      style: context.text.bodyLarge,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: validator,
    );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          field(
            _name,
            l.fieldCustomerName,
            120,
            validator: (v) => Validators.required(l, v),
          ),
          field(_phone, l.fieldPhone, 40, type: TextInputType.phone),
          field(_address, l.fieldAddress, 300),
          field(_note, l.fieldNote, 1000),
          if (failure case final failure?) ErrorNotice(failure.message(l)),
          BusyButton(label: l.save, busy: busy, onPressed: _save),
        ],
      ),
    );
  }
}
