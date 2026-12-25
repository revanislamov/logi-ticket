import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';

/// Formada seçilən hüquqlar.
class UserRights {
  const UserRights({required this.roleId, this.groupId, this.createOverride});

  final String roleId;
  final String? groupId;
  final bool? createOverride;

  Map<String, Object?> toJson() => {
    'roleId': roleId,
    'groupId': groupId,
    'createOverride': createOverride,
  };
}

/// İşçi hesabları. Yazma yalnız server vasitəsilədir.
abstract interface class UsersRepository {
  Stream<List<AppUser>> watchUsers(String companyId);

  /// Tam giriş adını qaytarır: `elvin.logi`.
  Future<String> createUser(
    String companyId, {
    required String name,
    required String username,
    required String password,
    required UserRights rights,
  });
  Future<void> updateUser(
    String companyId,
    String uid, {
    required String name,
    required UserRights rights,
    required bool active,
  });
  Future<void> setPassword(String companyId, String uid, String password);

  /// "Parolu unutdum": girişsiz işləyir, parolu dəyişmir.
  Future<void> askPasswordReset(String username);
  Future<void> dismissReset(String companyId, String uid);

  /// Yeni parol gözləyən rəhbərlər, bütün şirkətlərdən. Yalnız admin panelində.
  Stream<List<AppUser>> watchManagerResets();
}

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => FirebaseUsersRepository(
    FirebaseFirestore.instance,
    ref.watch(apiClientProvider),
  ),
);

final usersProvider = StreamProvider.autoDispose.family<List<AppUser>, String>(
  (ref, companyId) => ref.watch(usersRepositoryProvider).watchUsers(companyId),
);

final managerResetsProvider = StreamProvider.autoDispose<List<AppUser>>(
  (ref) => ref.watch(usersRepositoryProvider).watchManagerResets(),
);

/// Öz şirkətinin işçiləri, bağlı hesablar da daxil (köhnə işlərdə adları var).
final colleaguesProvider = Provider.autoDispose<List<AppUser>>((ref) {
  final companyId = ref.watch(currentUserProvider.select((u) => u?.companyId));
  if (companyId == null) return const [];
  return ref.watch(usersProvider(companyId)).value ?? const [];
});

final userNameProvider = Provider.autoDispose.family<String, String>(
  (ref, uid) =>
      ref
          .watch(colleaguesProvider)
          .where((u) => u.uid == uid)
          .firstOrNull
          ?.name ??
      '…',
);

class FirebaseUsersRepository implements UsersRepository {
  const FirebaseUsersRepository(this._db, this._api);

  final FirebaseFirestore _db;
  final ApiClient _api;

  @override
  Stream<List<AppUser>> watchUsers(String companyId) => _db
      .collection('users')
      .where('companyId', isEqualTo: companyId)
      .orderBy('name')
      .snapshots()
      .map((s) => [for (final d in s.docs) ?AppUser.fromMap(d.id, d.data())]);

  @override
  Future<String> createUser(
    String companyId, {
    required String name,
    required String username,
    required String password,
    required UserRights rights,
  }) async {
    final result = await _api.call('createUser', {
      'companyId': companyId,
      'name': name,
      'username': username,
      'password': password,
      ...rights.toJson(),
    });
    return result['username'] as String;
  }

  @override
  Future<void> updateUser(
    String companyId,
    String uid, {
    required String name,
    required UserRights rights,
    required bool active,
  }) => _api.call('updateUser', {
    'companyId': companyId,
    'uid': uid,
    'name': name,
    'active': active,
    ...rights.toJson(),
  });

  @override
  Future<void> setPassword(String companyId, String uid, String password) =>
      _api.call('setPassword', {
        'companyId': companyId,
        'uid': uid,
        'password': password,
      });

  @override
  Future<void> askPasswordReset(String username) => _api.call(
    'requestPasswordReset',
    {'username': username.trim().toLowerCase()},
  );

  @override
  Future<void> dismissReset(String companyId, String uid) =>
      _api.call('dismissReset', {'companyId': companyId, 'uid': uid});

  // Sorğusu olmayan sənəddə bu sahə yoxdur, ona görə nəticəyə düşmür.
  @override
  Stream<List<AppUser>> watchManagerResets() => _db
      .collection('users')
      .orderBy('resetAskedAt')
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            if (AppUser.fromMap(d.id, d.data()) case final user?
                when user.isManager)
              user,
        ],
      );
}
