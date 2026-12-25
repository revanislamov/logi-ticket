import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../company/domain/company.dart';
import '../domain/app_user.dart';
import '../domain/session.dart';

abstract interface class AuthRepository {
  /// Giriş vəziyyəti. Rol, hesab və şirkət dəyişəndə dərhal yenilənir.
  Stream<Session> watchSession();

  /// Platforma adminidirsə `true`, girişsiz `null`. Yalnız admin panelində.
  Stream<bool?> watchAdmin();
  Future<void> signIn(String username, String password);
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

final currentCompanyProvider = Provider<Company?>(
  (ref) => switch (ref.watch(sessionProvider).value) {
    SignedIn(:final company) => company,
    _ => null,
  },
);

/// Firebase Auth e-poçt istəyir, işçi isə yalnız ad yazır.
/// Domen serverdəki ilə eynidir (`server/src/accounts.js`).
String loginEmail(String username) =>
    '${username.trim().toLowerCase()}@areaticket.invalid';

class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  @override
  Stream<Session> watchSession() {
    StreamSubscription<User?>? accounts;
    StreamSubscription<Object?>? profile;
    StreamSubscription<Object?>? company;
    String? companyId;
    AppUser? user;
    Company? current;
    late final StreamController<Session> out;

    void stopCompany() {
      unawaited(company?.cancel());
      company = null;
      companyId = null;
      current = null;
    }

    void emit() {
      final u = user, c = current;
      if (u == null || c == null) return;
      out.add(c.active ? SignedIn(u, c) : const NoAccess(companyPaused: true));
    }

    // Çıxış anında dinləyicilər icazə xətası verir, bu normaldır.
    void onError(Object _) {
      if (_auth.currentUser != null) out.add(const NoAccess());
    }

    void watchCompany(String id) {
      if (companyId == id) return emit();
      stopCompany();
      companyId = id;
      company = _db.collection('companies').doc(id).snapshots().listen((doc) {
        if (!doc.exists && doc.metadata.isFromCache) return;
        current = Company.fromMap(doc.id, doc.data());
        current == null ? out.add(const NoAccess()) : emit();
      }, onError: onError);
    }

    void onAccount(User? account) {
      unawaited(profile?.cancel());
      profile = null;
      user = null;
      stopCompany();
      if (account == null) {
        out.add(const SignedOut());
        return;
      }
      profile = _db.collection('users').doc(account.uid).snapshots().listen((
        doc,
      ) {
        // Boş keş "profil yoxdur" demək deyil, serverin cavabını gözləyirik.
        if (!doc.exists && doc.metadata.isFromCache) return;
        user = AppUser.fromMap(doc.id, doc.data());
        if (user case AppUser(active: true, :final companyId)) {
          watchCompany(companyId);
        } else {
          stopCompany();
          out.add(const NoAccess());
        }
      }, onError: onError);
    }

    out = StreamController<Session>(
      onListen: () => accounts = _auth.authStateChanges().listen(onAccount),
      onCancel: () async {
        stopCompany();
        await profile?.cancel();
        await accounts?.cancel();
      },
    );
    return out.stream;
  }

  @override
  Stream<bool?> watchAdmin() => _auth.authStateChanges().asyncMap((user) async {
    if (user == null) return null;
    try {
      return (await _db.collection('admins').doc(user.uid).get()).exists;
    } on FirebaseException {
      return false;
    }
  });

  @override
  Future<void> signIn(String username, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: loginEmail(username),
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
