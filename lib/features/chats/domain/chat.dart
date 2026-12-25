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
    this.lastDeleted = false,
    this.lastHiddenFor = const [],
  });

  ChatSummary.fromMap(this.id, Map<String, dynamic> data)
    : lastText = data['lastText'] as String? ?? '',
      lastBy = data['lastBy'] as String? ?? '',
      lastAt = (data['lastAt'] as Timestamp?)?.toDate(),
      lastDeleted = data['lastDeleted'] == true,
      lastHiddenFor = _uids(data['lastHiddenFor']);

  final String id;
  final String lastText;
  final String lastBy;
  final DateTime? lastAt;

  /// Son mesaj hamıdan silinib.
  final bool lastDeleted;

  /// Son mesajı yalnız özündən silənlər.
  final List<String> lastHiddenFor;
}

List<String> _uids(Object? value) => [
  for (final uid in value as List? ?? const [])
    if (uid is String) uid,
];

@immutable
class Message {
  const Message({
    required this.id,
    required this.by,
    required this.text,
    this.photo,
    this.at,
    this.deletedBy,
    this.hiddenFor = const [],
  });

  Message.fromMap(this.id, Map<String, dynamic> data)
    : by = data['by'] as String? ?? '',
      text = data['text'] as String? ?? '',
      photo = (data['photo'] as Blob?)?.bytes,
      at = (data['at'] as Timestamp?)?.toDate(),
      deletedBy = data['deletedBy'] as String?,
      hiddenFor = _uids(data['hiddenFor']);

  final String id;
  final String by;
  final String text;
  final Uint8List? photo;
  final DateTime? at;

  /// Hamıdan silinib: mətn və şəkil yoxdur, yalnız iz qalır.
  final String? deletedBy;

  /// Mesajı yalnız özündən silənlər.
  final List<String> hiddenFor;

  bool get isDeleted => deletedBy != null;
}
