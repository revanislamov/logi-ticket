import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/app_user.dart';
import '../domain/session.dart';

abstract interface class AuthRepository {
  /// Giriş vəziyyəti. Rol dəyişəndə və hesab bağlananda dərhal yenilənir.
  Stream<Session> watchSession();
  Future<void> signIn(String email, String password);
  Future<void> signOut();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      FirebaseAuthRepository(FirebaseAuth.instance, FirebaseFirestore.instance),
);

final sessionProvider = StreamProvider<Session>(
  (ref) => ref.watch(authRepositoryProvider).watchSession(),
);

/// Daxil olmuş işçi, yoxdursa `null`.
final currentUserProvider = Provider<AppUser?>(
  (ref) => switch (ref.watch(sessionProvider).value) {
    SignedIn(:final user) => user,
    _ => null,
  },
);

class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  Stream<Session> watchSession() {
    StreamSubscription<User?>? accounts;
    StreamSubscription<Object?>? profile;
    late final StreamController<Session> out;

    void onAccount(User? account) {
      unawaited(profile?.cancel());
      profile = null;
      if (account == null) {
        out.add(const SignedOut());
        return;
      }
      profile = _db
          .collection('users')
          .doc(account.uid)
          .snapshots()
          .listen(
            (doc) {
              // Boş keş "profil yoxdur" demək deyil, serverin cavabını gözləyirik.
              if (!doc.exists && doc.metadata.isFromCache) return;
              final user = AppUser.fromMap(doc.id, doc.data());
              out.add(
                user != null && user.active ? SignedIn(user) : const NoAccess(),
              );
            },
            onError: (Object error) {
              // Çıxış anında dinləyici icazə xətası verir, bu normaldır.
              if (_auth.currentUser == null) return;
              out.add(const NoAccess());
            },
          );
    }

    out = StreamController<Session>(
      onListen: () => accounts = _auth.authStateChanges().listen(onAccount),
      onCancel: () async {
        await profile?.cancel();
        await accounts?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'invalid-credential' ||
        'invalid-email' ||
        'user-not-found' ||
        'wrong-password' ||
        'INVALID_LOGIN_CREDENTIALS' => AppFailure.invalidCredentials,
        'user-disabled' => AppFailure.accountBlocked,
        'too-many-requests' => AppFailure.tooManyAttempts,
        'network-request-failed' => AppFailure.offline,
        _ => AppFailure.unknown,
      };
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
