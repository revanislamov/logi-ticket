import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/location/location.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';

abstract interface class TasksRepository {
  /// Açıq və ya bitmiş son tapşırıqlar. İnternetsiz cihazdakı surət görünür.
  Stream<List<Task>> watchTasks(AppUser user, {required bool open});
  Stream<Task?> watchTask(AppUser user, String id);
  Stream<List<TaskEvent>> watchEvents(AppUser user, String id);
  Stream<List<Task>> watchCustomerTasks(AppUser user, String customerId);
  Future<Uint8List?> photo(AppUser user, String taskId, String photoId);
  Future<String> create(TaskDraft draft, List<Uint8List> photos);
  Future<void> update(String id, TaskDraft draft);
  Future<void> setStatus(
    String id,
    TaskStatus status, {
    String note,
    List<Uint8List> photos,
    SitePoint? location,
  });
  Future<void> sendBack(String id, String note);
}

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => FirebaseTasksRepository(
    FirebaseFirestore.instance,
    ref.watch(apiClientProvider),
  ),
);

/// Daxil olmuş işçinin axını. Çıxışda və işçi dəyişəndə yenidən qurulur.
Stream<T> _forUser<T>(Ref ref, Stream<T> Function(AppUser) build) {
  // Yalnız görünüşə təsir edən sahələr: ad dəyişəndə siyahı yenidən yüklənmir.
  ref.watch(
    currentUserProvider.select((u) => (u?.uid, u?.companyId, u?.level)),
  );
  final user = ref.read(currentUserProvider);
  return user == null ? const Stream.empty() : build(user);
}

final tasksProvider = StreamProvider.autoDispose.family<List<Task>, bool>(
  (ref, open) => _forUser(
    ref,
    (user) => ref.watch(tasksRepositoryProvider).watchTasks(user, open: open),
  ),
);

final taskProvider = StreamProvider.autoDispose.family<Task?, String>(
  (ref, id) => _forUser(
    ref,
    (user) => ref.watch(tasksRepositoryProvider).watchTask(user, id),
  ),
);

final taskEventsProvider = StreamProvider.autoDispose
    .family<List<TaskEvent>, String>(
      (ref, id) => _forUser(
        ref,
        (user) => ref.watch(tasksRepositoryProvider).watchEvents(user, id),
      ),
    );

final customerTasksProvider = StreamProvider.autoDispose
    .family<List<Task>, String>(
      (ref, id) => _forUser(
        ref,
        (user) =>
            ref.watch(tasksRepositoryProvider).watchCustomerTasks(user, id),
      ),
    );

final taskPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String taskId, String photoId})>((ref, key) async {
      final user = ref.read(currentUserProvider);
      if (user == null) return null;
      final bytes = await ref
          .watch(tasksRepositoryProvider)
          .photo(user, key.taskId, key.photoId);
      // Şəkil dəyişmir, ekran açıq qaldıqca yenidən oxunmasın.
      ref.keepAlive();
      return bytes;
    });

class FirebaseTasksRepository implements TasksRepository {
  const FirebaseTasksRepository(this._db, this._api);

  static const _openLimit = 200, _doneLimit = 50;

  final FirebaseFirestore _db;
  final ApiClient _api;

  CollectionReference<Map<String, dynamic>> _tasks(AppUser user) =>
      _db.collection('companies').doc(user.companyId).collection('tasks');

  /// Rəhbər hamısını, digərləri yalnız adı `viewers`-də olanı oxuya bilir.
  Query<Map<String, dynamic>> _visible(AppUser user) => user.isManager
      ? _tasks(user)
      : _tasks(user).where('viewers', arrayContains: user.uid);

  static List<Task> _list(QuerySnapshot<Map<String, dynamic>> snap) => [
    for (final doc in snap.docs) ?Task.fromMap(doc.id, doc.data()),
  ];

  @override
  Stream<List<Task>> watchTasks(AppUser user, {required bool open}) =>
      _visible(user)
          .where('open', isEqualTo: open)
          .orderBy('createdAt', descending: true)
          .limit(open ? _openLimit : _doneLimit)
          .snapshots()
          .map(_list);

  @override
  Stream<List<Task>> watchCustomerTasks(AppUser user, String customerId) =>
      _visible(user)
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .limit(_doneLimit)
          .snapshots()
          .map(_list);

  @override
  Stream<Task?> watchTask(AppUser user, String id) =>
      _tasks(user)
          .doc(id)
          .snapshots()
          .where((doc) => doc.exists || !doc.metadata.isFromCache)
          .map((doc) => Task.fromMap(doc.id, doc.data()));

  @override
  Stream<List<TaskEvent>> watchEvents(AppUser user, String id) =>
      _tasks(user)
          .doc(id)
          .collection('events')
          .orderBy('at', descending: true)
          .snapshots()
          .map((s) => [for (final d in s.docs) ?TaskEvent.fromMap(d.data())]);

  @override
  Future<Uint8List?> photo(AppUser user, String taskId, String photoId) async {
    final ref = _tasks(user).doc(taskId).collection('photos').doc(photoId);
    DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      doc = await ref.get(const GetOptions(source: Source.cache));
    } on FirebaseException {
      doc = await ref.get();
    }
    return (doc.data()?['data'] as Blob?)?.bytes;
  }

  static List<String> _encode(List<Uint8List> photos) => [
    for (final photo in photos) base64Encode(photo),
  ];

  @override
  Future<String> create(TaskDraft draft, List<Uint8List> photos) async {
    final result = await _api.call('createTask', {
      ...draft.toJson(),
      'photos': _encode(photos),
    });
    return result['id'] as String;
  }

  @override
  Future<void> update(String id, TaskDraft draft) =>
      _api.call('updateTask', {'id': id, ...draft.toJson()});

  @override
  Future<void> setStatus(
    String id,
    TaskStatus status, {
    String note = '',
    List<Uint8List> photos = const [],
    SitePoint? location,
  }) => _api.call('setStatus', {
    'id': id,
    'status': status.name,
    'note': note,
    'photos': _encode(photos),
    'location': location?.toJson(),
  });

  @override
  Future<void> sendBack(String id, String note) =>
      _api.call('returnTask', {'id': id, 'note': note});
}
