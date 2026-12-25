import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Tətbiq daxilindəki bildiriş. Bir tapşırığın və ya söhbətin xəbərləri birləşir.
@immutable
class NoticeItem {
  const NoticeItem({
    required this.id,
    required this.kind,
    required this.text,
    required this.actorName,
    required this.unread,
    this.taskId,
    this.chatId,
    this.at,
  });

  NoticeItem.fromMap(this.id, Map<String, dynamic> data)
    : kind = data['kind'] as String? ?? '',
      text = data['text'] as String? ?? '',
      actorName = data['actorName'] as String? ?? '',
      unread = (data['unread'] as num?)?.toInt() ?? 0,
      taskId = data['taskId'] as String?,
      chatId = data['chatId'] as String?,
      at = (data['at'] as Timestamp?)?.toDate();

  /// Serverdəki açar: `task_<id>` və ya `chat_<id>`.
  final String id;
  final String kind;
  final String text;
  final String actorName;
  final int unread;
  final String? taskId;
  final String? chatId;
  final DateTime? at;

  bool get isMessage => kind == 'message';
}
