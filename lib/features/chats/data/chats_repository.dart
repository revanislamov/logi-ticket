import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/errors/app_failure.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/chat.dart';

abstract interface class ChatsRepository {
  Stream<ChatSummary?> watchGeneral(String companyId);
  Stream<List<ChatSummary>> watchDirect(String companyId, String uid);

  /// Son mesajlar, ən yenisi birinci.
  Stream<List<Message>> watchMessages(String companyId, String chatId);
  Future<void> send(String chatId, String text, Uint8List? photo);

  /// `forAll` olmasa, mesajlar yalnız silənin özündən gizlənir.
  Future<void> delete(
    String chatId,
    List<String> messageIds, {
    required bool forAll,
  });
}

final chatsRepositoryProvider = Provider<ChatsRepository>(
  (ref) => FirebaseChatsRepository(
    FirebaseFirestore.instance,
    ref.watch(apiClientProvider),
  ),
);

final generalChatProvider = StreamProvider.autoDispose<ChatSummary?>((ref) {
  final cid = ref.watch(currentUserProvider.select((u) => u?.companyId));
  if (cid == null) return const Stream.empty();
  return ref.watch(chatsRepositoryProvider).watchGeneral(cid);
});

final directChatsProvider = StreamProvider.autoDispose<List<ChatSummary>>((
  ref,
) {
  final (cid, uid) = ref.watch(
    currentUserProvider.select((u) => (u?.companyId, u?.uid)),
  );
  if (cid == null || uid == null) return const Stream.empty();
  return ref.watch(chatsRepositoryProvider).watchDirect(cid, uid);
});

final messagesProvider = StreamProvider.autoDispose
    .family<List<Message>, String>((ref, chatId) {
      final (cid, uid) = ref.watch(
        currentUserProvider.select((u) => (u?.companyId, u?.uid)),
      );
      if (cid == null) return const Stream.empty();
      // İki nəfərin söhbəti ilk mesajla yaranır, ona qədər oxumaq olmur.
      if (chatId.startsWith('dm_') &&
          ref.watch(
            directChatsProvider.select(
              (chats) => chats.value?.every((c) => c.id != chatId) ?? false,
            ),
          )) {
        return Stream.value(const []);
      }
      return ref
          .watch(chatsRepositoryProvider)
          .watchMessages(cid, chatId)
          .map(
            (all) => [
              for (final m in all)
                if (!m.hiddenFor.contains(uid)) m,
            ],
          );
    }, retry: _retryMessages);

/// Tapşırığın söhbəti də ilk mesajla yaranır. Açıq qalan ekran başqasının
/// ilk mesajını görsün deyə, icazə xətasından sonra yenə yoxlanır.
Duration? _retryMessages(int count, Object error) =>
    AppFailure.ofRead(error) == AppFailure.notAllowed
    ? const Duration(seconds: 10)
    : ProviderContainer.defaultRetry(count, error);

class FirebaseChatsRepository implements ChatsRepository {
  const FirebaseChatsRepository(this._db, this._api);

  final FirebaseFirestore _db;
  final ApiClient _api;

  CollectionReference<Map<String, dynamic>> _chats(String companyId) =>
      _db.collection('companies').doc(companyId).collection('chats');

  @override
  Stream<ChatSummary?> watchGeneral(String companyId) =>
      _chats(companyId).doc(generalChatId).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : ChatSummary.fromMap(doc.id, data);
      });

  @override
  Stream<List<ChatSummary>> watchDirect(String companyId, String uid) =>
      _chats(companyId)
          .where('members', arrayContains: uid)
          .snapshots()
          .map(
            (s) => [
              for (final d in s.docs) ChatSummary.fromMap(d.id, d.data()),
            ],
          );

  @override
  Stream<List<Message>> watchMessages(String companyId, String chatId) =>
      _chats(companyId)
          .doc(chatId)
          .collection('messages')
          .orderBy('at', descending: true)
          .limit(100)
          .snapshots()
          .map(
            (s) => [for (final d in s.docs) Message.fromMap(d.id, d.data())],
          );

  @override
  Future<void> send(String chatId, String text, Uint8List? photo) =>
      _api.call('sendMessage', {
        'chatId': chatId,
        'text': text,
        'photo': photo == null ? null : base64Encode(photo),
      });

  @override
  Future<void> delete(
    String chatId,
    List<String> messageIds, {
    required bool forAll,
  }) => _api.call('deleteMessages', {
    'chatId': chatId,
    'messageIds': messageIds,
    'forAll': forAll,
  });
}
