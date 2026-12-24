import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/firebase/firebase_bootstrap.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/domain/user_role.dart';

/// İşçi hesabları. Yazma yalnız server funksiyaları ilədir.
abstract interface class UsersRepository {
  Stream<List<AppUser>> watchUsers();
  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });
  Future<void> updateUser(
    String uid, {
    required String name,
    required UserRole role,
    required bool active,
  });
  Future<void> setPassword(String uid, String password);
}

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) =>
      FirebaseUsersRepository(FirebaseFirestore.instance, firebaseFunctions),
);

final usersProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(usersRepositoryProvider).watchUsers(),
);

class FirebaseUsersRepository implements UsersRepository {
  const FirebaseUsersRepository(this._db, this._functions);

  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;

  @override
  Stream<List<AppUser>> watchUsers() => _db
      .collection('users')
      .orderBy('name')
      .snapshots()
      .map(
        (snap) => [
          for (final doc in snap.docs) ?AppUser.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) => _call('createUser', {
    'name': name,
    'email': email,
    'password': password,
    'role': role.name,
  });

  @override
  Future<void> updateUser(
    String uid, {
    required String name,
    required UserRole role,
    required bool active,
  }) => _call('updateUser', {
    'uid': uid,
    'name': name,
    'role': role.name,
    'active': active,
  });

  @override
  Future<void> setPassword(String uid, String password) =>
      _call('setUserPassword', {'uid': uid, 'password': password});

  Future<void> _call(String name, Map<String, Object> data) async {
    try {
      await _functions.httpsCallable(name).call<Object?>(data);
    } on FirebaseFunctionsException catch (e) {
      throw switch (e.code) {
        'already-exists' => AppFailure.emailTaken,
        'invalid-argument' => AppFailure.invalidInput,
        'permission-denied' ||
        'unauthenticated' ||
        'failed-precondition' => AppFailure.notAllowed,
        // Funksiya serverə yüklənməyib. İşçi tapılmayanda mesaj "user" olur.
        'not-found' when e.message != 'user' => AppFailure.notAvailable,
        'unavailable' || 'deadline-exceeded' => AppFailure.offline,
        _ => AppFailure.unknown,
      };
    }
  }
}
