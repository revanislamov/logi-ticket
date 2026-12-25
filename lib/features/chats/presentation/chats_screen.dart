import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../home/presentation/app_shell.dart';
import '../../inbox/data/inbox_repository.dart';
import '../../tasks/data/tasks_repository.dart';
import '../../users/data/users_repository.dart';
import '../data/chats_repository.dart';
import '../domain/chat.dart';

/// Ümumi söhbət və işçilərlə ikilik yazışmalar. Tapşırığın çatı öz içindədir.
class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final unread = ref.watch(unreadChatsProvider);
    final chats = {
      for (final c
          in ref.watch(directChatsProvider).value ?? const <ChatSummary>[])
        c.id: c,
    };
    final never = DateTime(2000);
    final people =
        [
          for (final p in ref.watch(colleaguesProvider))
            if (p.active && p.uid != me.uid)
              (person: p, chat: chats[directChatId(me.uid, p.uid)]),
        ]..sort((a, b) {
          final byTime = (b.chat?.lastAt ?? never).compareTo(
            a.chat?.lastAt ?? never,
          );
          return byTime != 0 ? byTime : a.person.name.compareTo(b.person.name);
        });
    final general = ref.watch(generalChatProvider).value;

    // Son mesajı özündən silibsə, nə mətni, nə saatı görünür.
    bool hidden(ChatSummary? chat) =>
        chat == null ||
        chat.lastBy.isEmpty ||
        chat.lastHiddenFor.contains(me.uid);
    String time(ChatSummary? chat) =>
        hidden(chat) ? '' : shortTime(context, chat?.lastAt);
    String preview(ChatSummary? chat, String fallback) => switch (chat) {
      null => fallback,
      _ when hidden(chat) => fallback,
      ChatSummary(lastDeleted: true) => l.messageDeleted,
      ChatSummary(lastText: '') => l.photo,
      ChatSummary(:final lastText) => lastText,
    };

    return ListView(
      padding: shellPadding,
      children: [
        Text(l.navChat, style: context.text.headlineMedium),
        const SizedBox(height: 12),
        _ChatTile(
          id: generalChatId,
          icon: Icons.groups_outlined,
          name: l.chatGeneral,
          preview: preview(general, l.chatGeneralHint),
          time: time(general),
          unread: unread[generalChatId] ?? 0,
        ),
        // Tapşırığın söhbəti öz içindədir, burada yalnız oxunmayanı çıxır.
        for (final MapEntry(key: id, value: count) in unread.entries)
          if (id != generalChatId && !id.startsWith('dm_'))
            _TaskChatTile(id, count),
        for (final (:person, :chat) in people)
          _ChatTile(
            id: directChatId(me.uid, person.uid),
            name: person.name,
            preview: preview(
              chat,
              ref.watch(currentCompanyProvider)?.roleName(person.roleId) ?? '',
            ),
            time: time(chat),
            unread: unread[directChatId(me.uid, person.uid)] ?? 0,
          ),
      ],
    );
  }
}

class _TaskChatTile extends ConsumerWidget {
  const _TaskChatTile(this.id, this.unread);

  final String id;
  final int unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = ref.watch(taskProvider(id)).value;
    if (task == null) return const SizedBox.shrink();
    return _ChatTile(
      id: id,
      icon: Icons.confirmation_number_outlined,
      name: '№${task.number}: ${task.text}',
      preview: AppLocalizations.of(context).noticeMessage,
      time: '',
      unread: unread,
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.id,
    required this.name,
    required this.preview,
    required this.time,
    required this.unread,
    this.icon,
  });

  final String id;
  final String name;
  final String preview;
  final String time;
  final int unread;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(AppSize.fieldRadius),
      onTap: () => context.push('/chat/$id'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: 14,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: icon == null ? c.surfaceHigh : c.accentSoft,
              child: icon == null
                  ? Text(
                      name.characters.first.toUpperCase(),
                      style: context.text.titleLarge,
                    )
                  : Icon(icon, color: c.onAccentSoft),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium!.copyWith(
                      color: unread > 0 ? c.ink : c.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 6,
              children: [
                Text(
                  time,
                  style: context.text.labelSmall!.copyWith(color: c.inkMuted),
                ),
                if (unread > 0)
                  Badge.count(
                    count: unread,
                    backgroundColor: c.accent,
                    textColor: c.onAccent,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
