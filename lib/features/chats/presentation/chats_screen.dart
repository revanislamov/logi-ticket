import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../home/presentation/app_shell.dart';
import '../../inbox/data/inbox_repository.dart';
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

    String preview(ChatSummary? chat, String fallback) => switch (chat) {
      null => fallback,
      ChatSummary(lastBy: '') => fallback,
      ChatSummary(lastText: '') => l.photo,
      ChatSummary(:final lastText) => lastText,
    };

    return ListView(
      padding: shellPadding,
      children: [
        Text(l.navChat, style: context.text.displayMedium),
        const SizedBox(height: 20),
        _ChatTile(
          id: generalChatId,
          icon: Icons.groups_outlined,
          name: l.chatGeneral,
          preview: preview(general, l.chatGeneralHint),
          time: general?.lastBy.isEmpty ?? true
              ? ''
              : shortTime(context, general?.lastAt),
          unread: unread[generalChatId] ?? 0,
        ),
        for (final (:person, :chat) in people)
          _ChatTile(
            id: directChatId(me.uid, person.uid),
            name: person.name,
            preview: preview(
              chat,
              ref.watch(currentCompanyProvider)?.roleName(person.roleId) ?? '',
            ),
            time: shortTime(context, chat?.lastAt),
            unread: unread[directChatId(me.uid, person.uid)] ?? 0,
          ),
      ],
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Panel(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push('/chat/$id'),
        child: Row(
          spacing: 14,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: icon == null ? c.surfaceHigh : c.accent,
              child: icon == null
                  ? Text(
                      name.characters.first.toUpperCase(),
                      style: context.text.titleLarge,
                    )
                  : Icon(icon, color: c.onAccent),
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
