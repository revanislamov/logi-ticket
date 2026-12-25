import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';

/// Səlahiyyət səviyyəsi. Rolun adını şirkət özü yazır, səviyyəni buradan seçir.
enum AccessLevel {
  manager,
  lead,
  worker,
  sales;

  String label(AppLocalizations l) => switch (this) {
    manager => l.levelManager,
    lead => l.levelLead,
    worker => l.levelWorker,
    sales => l.levelSales,
  };

  String help(AppLocalizations l) => switch (this) {
    manager => l.levelManagerHelp,
    lead => l.levelLeadHelp,
    worker => l.levelWorkerHelp,
    sales => l.levelSalesHelp,
  };
}

/// Şirkətin özü qurduğu siyahı bəndi: qrup və ya iş növü.
@immutable
class NamedItem {
  const NamedItem({required this.id, required this.name});

  /// Yeni, hələ saxlanmamış bənddə `null`. ID-ni server verir.
  final String? id;
  final String name;

  static List<NamedItem> listOf(Object? map) => _sorted([
    if (map is Map)
      for (final MapEntry(:key, :value) in map.entries)
        if (value case {'name': final String name})
          NamedItem(id: '$key', name: name),
  ]);

  static List<NamedItem> _sorted(List<NamedItem> items) =>
      items
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Map<String, Object?> toJson() => {'id': ?id, 'name': name};
}

@immutable
class CompanyRole {
  const CompanyRole({
    required this.id,
    required this.name,
    required this.level,
    required this.canCreate,
  });

  final String? id;
  final String name;
  final AccessLevel level;

  /// Bu roldakı işçilər tapşırıq yarada bilir. Rəhbər həmişə yaradır.
  final bool canCreate;

  static List<CompanyRole> listOf(Object? map) =>
      [
        if (map is Map)
          for (final MapEntry(:key, :value) in map.entries)
            if (value
                case {
                  'name': final String name,
                  'level': final String level,
                  'canCreate': final bool canCreate,
                }
                when AccessLevel.values.any((l) => l.name == level))
              CompanyRole(
                id: '$key',
                name: name,
                level: AccessLevel.values.byName(level),
                canCreate: canCreate,
              ),
      ]..sort((a, b) {
        final byLevel = a.level.index.compareTo(b.level.index);
        return byLevel != 0 ? byLevel : a.name.compareTo(b.name);
      });

  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': name,
    'level': level.name,
    'canCreate': canCreate,
  };
}

@immutable
class Company {
  const Company({
    required this.id,
    required this.name,
    required this.code,
    required this.active,
    this.roles = const [],
    this.groups = const [],
    this.jobTypes = const [],
  });

  static Company? fromMap(String id, Map<String, dynamic>? data) =>
      switch (data) {
        {
          'name': final String name,
          'code': final String code,
          'active': final bool active,
        } =>
          Company(
            id: id,
            name: name,
            code: code,
            active: active,
            roles: CompanyRole.listOf(data['roles']),
            groups: NamedItem.listOf(data['groups']),
            jobTypes: NamedItem.listOf(data['jobTypes']),
          ),
        _ => null,
      };

  final String id;
  final String name;

  /// Giriş adının sonu: `elvin.logi`. Sonradan dəyişmir.
  final String code;
  final bool active;
  final List<CompanyRole> roles;
  final List<NamedItem> groups;
  final List<NamedItem> jobTypes;

  String roleName(String roleId) =>
      roles.where((r) => r.id == roleId).firstOrNull?.name ?? '';

  String? groupName(String? groupId) =>
      groups.where((g) => g.id == groupId).firstOrNull?.name;
}
