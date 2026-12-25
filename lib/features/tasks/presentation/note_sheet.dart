import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';

/// Qeyd və şəkil pəncərəsi: "Bitdi", "Bitmədi" və "Geri qaytar" üçün.
/// Göndərilməsə bağlanmır, yazılan mətn itmir.
Future<bool> showNoteSheet(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  required bool noteRequired,
  required bool withPhotos,
  required Future<void> Function(String note, List<Uint8List> photos) onSubmit,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NoteSheet(
        title: title,
        label: label,
        action: action,
        noteRequired: noteRequired,
        withPhotos: withPhotos,
        onSubmit: onSubmit,
      ),
    ) ??
    false;

class _NoteSheet extends ConsumerStatefulWidget {
  const _NoteSheet({
    required this.title,
    required this.label,
    required this.action,
    required this.noteRequired,
    required this.withPhotos,
    required this.onSubmit,
  });

  final String title;
  final String label;
  final String action;
  final bool noteRequired;
  final bool withPhotos;
  final Future<void> Function(String, List<Uint8List>) onSubmit;

  @override
  ConsumerState<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends ConsumerState<_NoteSheet> with Submitting {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  var _photos = <Uint8List>[];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (busy || !_form.currentState!.validate()) return;
    final sent = await submit(
      () => widget.onSubmit(_note.text.trim(), _photos),
    );
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(widget.title, style: context.text.headlineMedium),
              TextFormField(
                controller: _note,
                minLines: 3,
                maxLines: 6,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                style: context.text.bodyLarge,
                decoration: InputDecoration(
                  labelText: widget.label,
                  alignLabelWithHint: true,
                  counterText: '',
                ),
                validator: (v) =>
                    widget.noteRequired && (v ?? '').trim().isEmpty
                    ? l.noteRequired
                    : null,
              ),
              if (widget.withPhotos)
                PhotoField(
                  photos: _photos,
                  onChanged: (p) => setState(() => _photos = p),
                ),
              if (failure case final failure?) ErrorNotice(failure.message(l)),
              BusyButton(label: widget.action, busy: busy, onPressed: _send),
            ],
          ),
        ),
      ),
    );
  }
}
