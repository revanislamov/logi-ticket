import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/foundation.dart';

import '../../company/domain/company.dart';

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.companyId,
    required this.name,
    required this.username,
    required this.roleId,
    required this.level,
    required this.active,
    this.groupId,
    this.canCreate = false,
    this.createOverride,
    this.resetAskedAt,
  });

  /// Natamam və ya tanınmayan sənəd üçün `null` qaytarır.
  static AppUser? fromMap(String uid, Map<String, dynamic>? data) =>
      switch (data) {
        {
          'companyId': final String companyId,
          'name': final String name,
          'username': final String username,
          'roleId': final String roleId,
          'level': final String level,
          'active': final bool active,
        }
            when AccessLevel.values.any((l) => l.name == level) =>
          AppUser(
            uid: uid,
            companyId: companyId,
            name: name,
            username: username,
            roleId: roleId,
            level: AccessLevel.values.byName(level),
            active: active,
            groupId: data['groupId'] as String?,
            canCreate: data['canCreate'] == true,
            createOverride: data['createOverride'] as bool?,
            resetAskedAt: switch (data['resetAskedAt']) {
              final Timestamp t => t.toDate(),
              _ => null,
            },
          ),
        _ => null,
      };

  final String uid;
  final String companyId;
  final String name;

  /// Giriş adı, şirkət kodu ilə birlikdə: `elvin.logi`.
  final String username;
  final String roleId;
  final AccessLevel level;
  final String? groupId;

  /// Son nəticə: roldan və ya işçiyə ayrıca verilmiş icazədən.
  final bool canCreate;

  /// İşçiyə ayrıca verilmiş icazə, `null` olanda rolunki keçir.
  final bool? createOverride;
  final bool active;

  /// Parolunu unudub yeni parol istəyib. Sorğu yoxdursa `null`.
  final DateTime? resetAskedAt;

  bool get isManager => level == AccessLevel.manager;
  bool get seesReports => isManager || level == AccessLevel.lead;
}
