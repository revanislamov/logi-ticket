import 'dart:typed_data';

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
import '../../users/data/users_repository.dart';
import '../data/chats_repository.dart';
import '../domain/chat.dart';

class ChatScreen extends ConsumerWidget {
  const ChatScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final String title;
    var fallback = '/chats';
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
    }
    final messages = ref.watch(messagesProvider(id));
    return MarkRead(
      noticeId: 'chat_$id',
      child: PageFrame(
        title: title,
        fallback: fallback,
        scroll: false,
        maxWidth: 720,
        bottom: _Composer(id),
        child: switch (messages) {
          AsyncValue(value: []) => CenteredNotice(
            icon: Icons.chat_bubble_outline,
            title: l.chatEmptyTitle,
            body: l.chatEmptyBody,
          ),
          AsyncValue(:final value?) => ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSize.gutter,
              vertical: 12,
            ),
            itemCount: value.length,
            itemBuilder: (context, i) => _Bubble(
              value[i],
              mine: value[i].by == me.uid,
              // Ardıcıl mesajlarda ad bir dəfə yazılır.
              showName:
                  value[i].by != me.uid &&
                  !id.startsWith('dm_') &&
                  (i == value.length - 1 || value[i + 1].by != value[i].by),
            ),
          ),
          AsyncError() => Padding(
            padding: const EdgeInsets.all(AppSize.gutter),
            child: ErrorNotice(AppFailure.notAllowed.message(l)),
          ),
          _ => const Loading(),
        },
      ),
    );
  }
}

class _Bubble extends ConsumerWidget {
  const _Bubble(this.message, {required this.mine, required this.showName});

  final Message message;
  final bool mine;
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final ink = mine ? c.onAccent : c.ink;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: 6,
          left: mine ? 48 : 0,
          right: mine ? 0 : 48,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: mine ? c.accent : c.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                if (showName)
                  Text(
                    ref.watch(userNameProvider(message.by)),
                    style: context.text.labelMedium!.copyWith(color: c.accent),
                  ),
                if (message.photo case final photo?)
                  PhotoThumb(photo, size: 200),
                if (message.text.isNotEmpty)
                  SelectableText(
                    message.text,
                    style: context.text.bodyLarge!.copyWith(color: ink),
                  ),
                Text(
                  shortTime(context, message.at),
                  style: context.text.labelSmall!.copyWith(
                    color: mine ? c.onAccent : c.inkMuted,
                    fontSize: 12,
                  ),
                ),
              ],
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
    if (sent && photo == null) _text.clear();
  }

  Future<void> _photo() async {
    List<Uint8List> picked;
    try {
      picked = await ref
          .read(photoPickerProvider)
          .pick(camera: false, limit: 1);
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            IconButton(
              tooltip: l.photoGallery,
              icon: const Icon(Icons.image_outlined),
              onPressed: busy ? null : _photo,
            ),
            Expanded(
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
      ],
    );
  }
}
