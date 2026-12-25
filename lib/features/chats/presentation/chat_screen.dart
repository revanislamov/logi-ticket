import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/photos.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../inbox/presentation/mark_read.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../tasks/presentation/task_visuals.dart';
import '../../users/data/users_repository.dart';
import '../data/chats_repository.dart';
import '../domain/chat.dart';

/// Bir dəfəyə silinən mesajların sayı (`server/src/chats.js`-də eynidir).
const _maxSelected = 50;

final _isDesktop = switch (defaultTargetPlatform) {
  TargetPlatform.android || TargetPlatform.iOS => false,
  _ => true,
};

/// Söhbət. Basıb saxlayanda mesaj seçilir, yuxarıda kopyalamaq və silmək
/// görünür. Kompüterdə bir klik kifayətdir.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _selected = <String>{};
  var _deleting = false;

  void _toggle(Message message) => setState(() {
    if (!_selected.remove(message.id) && _selected.length < _maxSelected) {
      _selected.add(message.id);
    }
  });

  void _clear() => setState(_selected.clear);

  Future<void> _copy(List<Message> chosen) async {
    final l = AppLocalizations.of(context);
    _clear();
    await Clipboard.setData(
      ClipboardData(text: chosen.reversed.map((m) => m.text).join('\n')),
    );
    if (mounted) showNote(context, l.messageCopied);
  }

  Future<void> _delete(List<Message> chosen, {required bool canForAll}) async {
    final forAll = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(chosen.length, canForAll: canForAll),
    );
    if (forAll == null || !mounted) return;
    final l = AppLocalizations.of(context);
    setState(() => _deleting = true);
    AppFailure? failed;
    try {
      await ref.read(chatsRepositoryProvider).delete(widget.id, [
        for (final m in chosen) m.id,
      ], forAll: forAll);
    } on AppFailure catch (e) {
      failed = e;
    }
    if (!mounted) return;
    setState(() {
      _deleting = false;
      if (failed == null) _selected.clear();
    });
    if (failed != null) showNote(context, failed.message(l));
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final l = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final String title;
    var fallback = '/chats';
    // Hələ mesaj yazılmayan söhbət serverdə yoxdur və oxunmur.
    var mayBeNew = id.startsWith('dm_');
    if (id == generalChatId) {
      title = l.chatGeneral;
    } else if (id.startsWith('dm_')) {
      title =
          ref
              .watch(colleaguesProvider)
              .where((u) => directChatId(me.uid, u.uid) == id)
              .firstOrNull
              ?.name ??
          l.navChat;
    } else {
      final task = ref.watch(taskProvider(id)).value;
      title = task == null ? l.navChat : '№${task.number}: ${task.text}';
      fallback = '/tasks/$id';
      mayBeNew = task != null;
    }
    final messages = ref.watch(messagesProvider(id));
    final failure = switch (messages.error) {
      null => null,
      final error => AppFailure.ofRead(error),
    };
    final empty = CenteredNotice(
      icon: Icons.chat_bubble_outline,
      title: l.chatEmptyTitle,
      body: l.chatEmptyBody,
    );
    final chosen = [
      for (final m in messages.value ?? const <Message>[])
        if (_selected.contains(m.id)) m,
    ];
    // Serverdəki qaydanın eynisi (`server/src/chats.js`).
    final any = me.isManager && !id.startsWith('dm_');
    final live = chosen.where((m) => !m.isDeleted);
    final canForAll =
        live.isNotEmpty && (any || live.every((m) => m.by == me.uid));
    return MarkRead(
      noticeId: 'chat_$id',
      child: PageFrame(
        title: chosen.isEmpty ? title : l.messagesSelected(chosen.length),
        fallback: fallback,
        scroll: false,
        maxWidth: 720,
        onClose: chosen.isEmpty ? null : _clear,
        actions: [
          if (chosen.isNotEmpty && chosen.every((m) => m.text.isNotEmpty))
            IconButton(
              tooltip: l.messageCopy,
              icon: const Icon(Icons.copy_outlined),
              onPressed: () => _copy(chosen),
            ),
          if (chosen.isNotEmpty)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleting
                  ? null
                  : () => _delete(chosen, canForAll: canForAll),
            ),
        ],
        bottom: _Composer(id),
        child: switch (messages) {
          AsyncValue(value: []) => empty,
          AsyncValue(:final value?) => ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: value.length,
            itemBuilder: (context, i) => _Bubble(
              value[i],
              key: ValueKey(value[i].id),
              mine: value[i].by == me.uid,
              selected: _selected.contains(value[i].id),
              selecting: chosen.isNotEmpty,
              onSelect: _deleting ? null : () => _toggle(value[i]),
              // Ardıcıl mesajlarda ad bir dəfə yazılır.
              showName:
                  value[i].by != me.uid &&
                  !id.startsWith('dm_') &&
                  (i == value.length - 1 || value[i + 1].by != value[i].by),
            ),
          ),
          _ when failure == AppFailure.notAllowed && mayBeNew => empty,
          _ when failure != null => Padding(
            padding: const EdgeInsets.all(AppSize.gutter),
            child: ErrorNotice(failure.message(l)),
          ),
          _ => const Loading(),
        },
      ),
    );
  }
}

/// `true`: hamıdan, `false`: yalnız özündən, `null`: imtina.
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog(this.count, {required this.canForAll});

  final int count;
  final bool canForAll;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final danger = TextButton.styleFrom(
      foregroundColor: context.colors.danger,
      minimumSize: const Size(AppSize.touch, AppSize.touch),
    );
    void close(bool? forAll) => Navigator.of(context).pop(forAll);
    return AlertDialog(
      title: Text(l.messageDeleteAsk(count)),
      actionsOverflowAlignment: OverflowBarAlignment.end,
      // Düymələr alt-altadır: ən geniş təsir edən yuxarıda.
      actions: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (canForAll)
              TextButton(
                style: danger,
                onPressed: () => close(true),
                child: Text(l.messageDeleteAll),
              ),
            TextButton(
              style: danger,
              onPressed: () => close(false),
              child: Text(l.messageDeleteMine),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: context.colors.ink,
                minimumSize: const Size(AppSize.touch, AppSize.touch),
              ),
              onPressed: () => close(null),
              child: Text(l.cancel),
            ),
          ],
        ),
      ],
    );
  }
}

class _Bubble extends ConsumerWidget {
  const _Bubble(
    this.message, {
    required this.mine,
    required this.showName,
    required this.selected,
    required this.selecting,
    required this.onSelect,
    super.key,
  });

  final Message message;
  final bool mine;
  final bool showName;
  final bool selected;

  /// Seçim başlayıb: şəkil açılmır, basmaq mesajı seçir.
  final bool selecting;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final deletedBy = message.deletedBy;
    return GestureDetector(
      // Mesajın yanındakı boşluq da sayılır, WhatsApp-dakı kimi.
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: selecting ? onSelect : null,
      onLongPress: onSelect,
      onSecondaryTap: onSelect,
      child: ColoredBox(
        color: selected ? c.surfaceHigh : Colors.transparent,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSize.gutter + (mine ? 48 : 0),
            3,
            AppSize.gutter + (mine ? 0 : 48),
            3,
          ),
          child: Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: Material(
              color: mine ? c.accentSoft : c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: selected ? c.onAccentSoft : c.edge),
              ),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                selected: selected,
                child: InkWell(
                  onTap: selecting || _isDesktop ? onSelect : null,
                  onLongPress: onSelect,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        if (showName)
                          Text(
                            ref.watch(userNameProvider(message.by)),
                            style: context.text.labelMedium!.copyWith(
                              color: c.onAccentSoft,
                            ),
                          ),
                        if (deletedBy != null)
                          IconLine(
                            Icons.block,
                            deletedBy == ref.watch(currentUserProvider)?.uid
                                ? l.messageGoneMine
                                : deletedBy == message.by
                                ? l.messageGone
                                : l.messageGoneBy(
                                    ref.watch(userNameProvider(deletedBy)),
                                  ),
                            shrink: true,
                          ),
                        if (message.photo case final photo?)
                          IgnorePointer(
                            ignoring: selecting,
                            child: PhotoThumb(photo, size: 200),
                          ),
                        if (message.text.isNotEmpty)
                          Text(message.text, style: context.text.bodyLarge),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            if (selected)
                              Icon(
                                Icons.check_circle,
                                size: 16,
                                color: c.onAccentSoft,
                              ),
                            Text(
                              shortTime(context, message.at),
                              style: context.text.labelSmall!.copyWith(
                                color: c.inkMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Composer extends ConsumerStatefulWidget {
  const _Composer(this.chatId);

  final String chatId;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> with Submitting {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send([Uint8List? photo]) async {
    final text = photo == null ? _text.text.trim() : '';
    if (busy || (text.isEmpty && photo == null)) return;
    final sent = await submit(
      () => ref.read(chatsRepositoryProvider).send(widget.chatId, text, photo),
    );
    // Göndərilməyən mətn sahədə qalır.
    if (!sent) return;
    if (photo == null) _text.clear();
    // İlk mesajdan sonra söhbət artıq var, gözləmədən oxunur.
    final messages = messagesProvider(widget.chatId);
    if (mounted && ref.read(messages).hasError) ref.invalidate(messages);
  }

  /// Telefonda kamera və ya qalereya soruşulur, kompüterdə kamera yoxdur.
  Future<bool?> _askCamera() => showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (context) {
      final l = AppLocalizations.of(context);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (camera, icon, label) in [
            (true, Icons.photo_camera_outlined, l.photoCamera),
            (false, Icons.photo_library_outlined, l.photoGallery),
          ])
            ListTile(
              minTileHeight: AppSize.step,
              leading: Icon(icon),
              title: Text(label, style: context.text.titleMedium),
              onTap: () => Navigator.of(context).pop(camera),
            ),
          const SizedBox(height: 16),
        ],
      );
    },
  );

  Future<void> _photo() async {
    final camera = _isDesktop ? false : await _askCamera();
    if (camera == null || !mounted) return;
    List<Uint8List> picked;
    try {
      picked = await ref
          .read(photoPickerProvider)
          .pick(camera: camera, limit: 1);
    } on Exception {
      if (mounted) {
        showNote(
          context,
          AppFailure.badPhoto.message(AppLocalizations.of(context)),
        );
      }
      return;
    }
    if (picked.isNotEmpty && mounted) await _send(picked.first);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (failure case final failure?) ErrorNotice(failure.message(l)),
        // Düyməyə basanda yazı sahəsi fokusu itirməsin.
        TextFieldTapRegion(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              IconButton(
                tooltip: l.photo,
                icon: const Icon(Icons.image_outlined),
                onPressed: busy ? null : _photo,
              ),
              Expanded(
                child: CallbackShortcuts(
                  // Shift+Enter yeni sətirdir. Telefonda Enter həmişə yeni sətirdir.
                  bindings: _isDesktop
                      ? {const SingleActivator(LogicalKeyboardKey.enter): _send}
                      : const {},
                  child: TextField(
                    controller: _text,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 2000,
                    textCapitalization: TextCapitalization.sentences,
                    style: context.text.bodyLarge,
                    decoration: InputDecoration(
                      hintText: l.chatHint,
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l.chatSend,
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.accent,
                  foregroundColor: context.colors.onAccent,
                ),
                icon: busy
                    ? SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: context.colors.onAccent,
                        ),
                      )
                    : const Icon(Icons.arrow_upward),
                onPressed: busy ? () {} : _send,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
