import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

const generalChatId = 'general';

/// İki nəfərlik söhbətin ID-si hər iki tərəfdə eynidir.
String directChatId(String a, String b) =>
    a.compareTo(b) < 0 ? 'dm_${a}_$b' : 'dm_${b}_$a';

/// Söhbətin son mesajı, siyahı üçün.
@immutable
class ChatSummary {
  const ChatSummary({
    required this.id,
    required this.lastText,
    required this.lastBy,
    this.lastAt,
  });

  ChatSummary.fromMap(this.id, Map<String, dynamic> data)
    : lastText = data['lastText'] as String? ?? '',
      lastBy = data['lastBy'] as String? ?? '',
      lastAt = (data['lastAt'] as Timestamp?)?.toDate();

  final String id;
  final String lastText;
  final String lastBy;
  final DateTime? lastAt;
}

@immutable
class Message {
  const Message({required this.by, required this.text, this.photo, this.at});

  Message.fromMap(Map<String, dynamic> data)
    : by = data['by'] as String? ?? '',
      text = data['text'] as String? ?? '',
      photo = (data['photo'] as Blob?)?.bytes,
      at = (data['at'] as Timestamp?)?.toDate();

  final String by;
  final String text;
  final Uint8List? photo;
  final DateTime? at;
}
