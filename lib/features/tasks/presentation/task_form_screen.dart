import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../core/widgets/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../company/domain/company.dart';
import '../../customers/domain/customer.dart';
import '../../customers/presentation/customer_picker.dart';
import '../../users/data/users_repository.dart';
import '../data/tasks_repository.dart';
import '../domain/task.dart';
import 'task_visuals.dart';

/// Mövcud tapşırığı yükləyib formanı açır.
class EditTaskScreen extends ConsumerWidget {
  const EditTaskScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loaded = ref.watch(taskProvider(id));
    if (loaded.value case final task?) {
      return TaskFormScreen(key: ValueKey(id), task: task);
    }
    return loaded.isLoading
        ? const PageFrame(title: '', fallback: '/', child: Loading())
        : const TaskMissing();
  }
}

/// Tapşırıq bir mətndir, qalan sahələrin hamısı istəyə bağlıdır.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({this.task, super.key});

  final Task? task;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen>
    with Submitting {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.task?.text);
  late final _customer = TextEditingController(text: widget.task?.customerName);
  late final _phone = TextEditingController(text: widget.task?.phone);
  late final _address = TextEditingController(text: widget.task?.address);
  late var _customerId = widget.task?.customerId;
  late var _jobTypeId = widget.task?.jobTypeId;
  late var _urgent = widget.task?.urgent ?? false;
  late var _dueAt = widget.task?.dueAt;
  late var _groupId = widget.task?.groupId;
  late final _assignees = {...?widget.task?.assigneeIds};
  var _photos = <Uint8List>[];

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    // Qrup başçısı yalnız öz qrupuna tapşırıq verir.
    if (user?.level == AccessLevel.lead) _groupId ??= user!.groupId;
  }

  @override
  void dispose() {
    _text.dispose();
    _customer.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _choose(Customer customer) => setState(() {
    _customerId = customer.id;
    _customer.text = customer.name;
    if (customer.phone.isNotEmpty) _phone.text = customer.phone;
    if (customer.address.isNotEmpty) _address.text = customer.address;
  });

  Future<void> _pickDue() async {
    final now = DateTime.now();
    final start = _dueAt ?? now;
    final day = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: DateUtils.dateOnly(now),
      lastDate: DateTime(now.year + 2),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _dueAt == null
          ? const TimeOfDay(hour: 18, minute: 0)
          : TimeOfDay.fromDateTime(_dueAt!),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dueAt = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _submit() async {
    if (busy || !validForm(_form)) return;
    final l = AppLocalizations.of(context);
    final repository = ref.read(tasksRepositoryProvider);
    final task = widget.task;
    final draft = TaskDraft(
      text: _text.text.trim(),
      customerId: _customerId,
      customerName: _customer.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      jobTypeId: _jobTypeId,
      urgent: _urgent,
      dueAt: _dueAt,
      groupId: _groupId,
      assigneeIds: _assignees.toList(),
    );
    final sent = await submit(
      () => task == null
          ? repository.create(draft, _photos)
          : repository.update(task.id, draft),
    );
    if (!sent || !mounted) return;
    showNote(context, task == null ? l.taskCreated : l.saved);
    PageFrame.leave(context, '/');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final company = ref.watch(currentCompanyProvider);
    if (user == null || company == null) return const SizedBox.shrink();
    final isLead = user.level == AccessLevel.lead;
    final people = [
      for (final p in ref.watch(colleaguesProvider))
        // Bağlanmış işçi yalnız artıq seçilibsə görünür ki, çıxarmaq olsun.
        if ((p.active || _assignees.contains(p.uid)) &&
            (_groupId == null || p.groupId == _groupId) &&
            p.level != AccessLevel.sales)
          p,
    ];

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(title, style: context.text.titleLarge),
          child,
        ],
      ),
    );

    return PageFrame(
      title: widget.task == null ? l.taskNew : l.taskEdit,
      fallback: '/',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (failure case final failure?) ErrorNotice(failure.message(l)),
          BusyButton(
            label: widget.task == null ? l.taskSend : l.save,
            busy: busy,
            onPressed: _submit,
          ),
        ],
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _text,
              minLines: 4,
              maxLines: 10,
              maxLength: 4000,
              textCapitalization: TextCapitalization.sentences,
              style: context.text.bodyLarge,
              decoration: InputDecoration(
                labelText: l.fieldTaskText,
                hintText: l.fieldTaskHint,
                alignLabelWithHint: true,
                counterText: '',
              ),
              validator: (v) => Validators.required(l, v),
            ),
            if (widget.task == null) ...[
              const SizedBox(height: 12),
              PhotoField(
                photos: _photos,
                onChanged: (p) => setState(() => _photos = p),
              ),
            ],
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.taskUrgent, style: context.text.titleMedium),
              value: _urgent,
              onChanged: (v) => setState(() => _urgent = v),
            ),
            section(
              l.fieldAssignees,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (company.groups.isNotEmpty && !isLead)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final g in company.groups)
                          ChoiceChip(
                            avatar: const Icon(Icons.groups_outlined),
                            showCheckmark: false,
                            label: Text(g.name),
                            selected: _groupId == g.id,
                            onSelected: (on) => setState(() {
                              _groupId = on ? g.id : null;
                              _assignees.clear();
                            }),
                          ),
                      ],
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in people)
                        FilterChip(
                          label: Text(p.name),
                          selected: _assignees.contains(p.uid),
                          onSelected: (on) => setState(
                            () => on
                                ? _assignees.add(p.uid)
                                : _assignees.remove(p.uid),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    _assignees.isNotEmpty
                        ? l.assignChosen(_assignees.length)
                        : _groupId == null
                        ? l.assignNobody
                        : l.assignGroup,
                    style: context.text.bodyMedium!.copyWith(
                      color: context.colors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            section(
              l.fieldDue,
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        _dueAt == null
                            ? l.dueChoose
                            : shortTime(context, _dueAt),
                      ),
                      onPressed: _pickDue,
                    ),
                  ),
                  if (_dueAt != null)
                    IconButton(
                      tooltip: l.dueClear,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _dueAt = null),
                    ),
                ],
              ),
            ),
            if (company.jobTypes.isNotEmpty)
              section(
                l.fieldJobType,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final j in company.jobTypes)
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(j.name),
                        selected: _jobTypeId == j.id,
                        onSelected: (on) =>
                            setState(() => _jobTypeId = on ? j.id : null),
                      ),
                  ],
                ),
              ),
            section(
              l.fieldCustomer,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (user.canCreate)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.contacts_outlined),
                      label: Text(l.customerFromBase),
                      onPressed: () async {
                        final chosen = await showCustomerPicker(context);
                        if (chosen != null && mounted) _choose(chosen);
                      },
                    ),
                  TextFormField(
                    controller: _customer,
                    maxLength: 120,
                    style: context.text.bodyLarge,
                    decoration: InputDecoration(
                      labelText: l.fieldCustomerName,
                      counterText: '',
                    ),
                    // Ad əl ilə dəyişəndə bazadakı müştəri ilə bağ qırılır.
                    onChanged: (_) => _customerId = null,
                  ),
                  TextFormField(
                    controller: _phone,
                    maxLength: 40,
                    keyboardType: TextInputType.phone,
                    style: context.text.bodyLarge,
                    decoration: InputDecoration(
                      labelText: l.fieldPhone,
                      counterText: '',
                    ),
                  ),
                  TextFormField(
                    controller: _address,
                    maxLength: 300,
                    maxLines: null,
                    style: context.text.bodyLarge,
                    decoration: InputDecoration(
                      labelText: l.fieldAddress,
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
