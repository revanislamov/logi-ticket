import 'package:flutter/foundation.dart';

import 'user_role.dart';

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.active,
  });

  /// Tanınmayan və ya natamam sənəd üçün `null` qaytarır.
  static AppUser? fromMap(String uid, Map<String, dynamic>? data) =>
      switch (data) {
        {
          'name': final String name,
          'email': final String email,
          'role': final String role,
          'active': final bool active,
        }
            when UserRole.values.any((r) => r.name == role) =>
          AppUser(
            uid: uid,
            name: name,
            email: email,
            role: UserRole.values.byName(role),
            active: active,
          ),
        _ => null,
      };

  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final bool active;

  bool get isDirector => role == UserRole.director;
}
