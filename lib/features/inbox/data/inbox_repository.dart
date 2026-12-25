import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../domain/notice_item.dart';

abstract interface class InboxRepository {
  Stream<List<NoticeItem>> watch(String uid);
  Future<void> markRead(String uid, String id);
}

final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => FirebaseInboxRepository(FirebaseFirestore.instance),
);

final inboxProvider = StreamProvider.autoDispose<List<NoticeItem>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  if (uid == null) return const Stream.empty();
  return ref.watch(inboxRepositoryProvider).watch(uid);
});

/// Oxunmamış tapşırıq bildirişlərinin sayı.
final unreadTasksProvider = Provider.autoDispose<int>(
  (ref) => (ref.watch(inboxProvider).value ?? const [])
      .where((n) => !n.isMessage && n.unread > 0)
      .length,
);

/// Oxunmamış mesajlar: söhbət ID-si → say.
final unreadChatsProvider = Provider.autoDispose<Map<String, int>>(
  (ref) => {
    for (final n in ref.watch(inboxProvider).value ?? const <NoticeItem>[])
      if (n.isMessage && n.unread > 0) ?n.chatId: n.unread,
  },
);

class FirebaseInboxRepository implements InboxRepository {
  const FirebaseInboxRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _inbox(String uid) =>
      _db.collection('users').doc(uid).collection('inbox');

  @override
  Stream<List<NoticeItem>> watch(String uid) => _inbox(uid)
      .orderBy('at', descending: true)
      .limit(60)
      .snapshots()
      .map((s) => [for (final d in s.docs) NoticeItem.fromMap(d.id, d.data())]);

  @override
  Future<void> markRead(String uid, String id) =>
      _inbox(uid).doc(id).update({'unread': 0});
}
