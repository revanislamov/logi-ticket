import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../chats/domain/chat.dart';
import '../data/inbox_repository.dart';
import '../domain/notice_item.dart';

String noticeLabel(AppLocalizations l, String kind) => switch (kind) {
  'assigned' => l.noticeAssigned,
  'updated' => l.noticeUpdated,
  'returned' => l.noticeReturned,
  'onWay' => l.noticeOnWay,
  'inProgress' => l.noticeStarted,
  'done' => l.noticeDone,
  'blocked' => l.noticeBlocked,
  _ => l.noticeMessage,
};

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return PageFrame(
      title: l.inboxTitle,
      fallback: '/',
      child: switch (ref.watch(inboxProvider)) {
        AsyncValue(value: []) => CenteredNotice(
          icon: Icons.notifications_none,
          title: l.inboxEmpty,
          body: l.inboxEmptyBody,
        ),
        AsyncValue(:final value?) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [for (final n in value) _NoticeTile(n)],
        ),
        AsyncError() => ErrorNotice(AppFailure.unknown.message(l)),
        _ => const Loading(),
      },
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile(this.notice);

  final NoticeItem notice;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final fresh = notice.unread > 0;
    return Panel(
      onTap: () => context.push(
        notice.isMessage ? '/chat/${notice.chatId}' : '/tasks/${notice.taskId}',
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Icon(
            fresh ? Icons.circle : Icons.circle_outlined,
            size: 14,
            color: fresh ? c.accent : c.outline,
            semanticLabel: fresh ? l.noticeUnread : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  notice.chatId == generalChatId
                      ? l.chatGeneral
                      : notice.isMessage && notice.taskId != null
                      ? l.chatTask
                      : noticeLabel(l, notice.kind),
                  style: context.text.titleMedium,
                ),
                Text(
                  '${notice.actorName}: '
                  '${notice.text.isEmpty ? l.messageDeleted : notice.text}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          Text(
            shortTime(context, notice.at),
            style: context.text.labelSmall!.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}
