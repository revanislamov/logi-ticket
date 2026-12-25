import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../domain/company.dart';

/// Şirkət ayarları. Həm şirkətin rəhbəri, həm platforma admini işlədir.
abstract interface class CompanyRepository {
  Stream<List<Company>> watchAll();
  Stream<Company?> watch(String id);
  Stream<Uint8List?> watchLogo(String id);
  Future<void> save(
    String id, {
    required String name,
    required List<CompanyRole> roles,
    required List<NamedItem> groups,
    required List<NamedItem> jobTypes,
  });

  /// Yerləşdirilməmiş şəkil, "Yerini düzəlt" üçün.
  Future<Uint8List?> logoSource(String id);

  /// `logo` boşdursa, silinir. `source` seçilən şəklin özüdür.
  Future<void> saveLogo(String id, Uint8List? logo, {Uint8List? source});

  // Yalnız admin panelində.
  Future<String> create({
    required String name,
    required String code,
    required String managerName,
    required String username,
    required String password,
  });
  Future<void> setActive(String id, {required bool active});
}

final companyRepositoryProvider = Provider<CompanyRepository>(
  (ref) => FirebaseCompanyRepository(
    FirebaseFirestore.instance,
    ref.watch(apiClientProvider),
  ),
);

final companiesProvider = StreamProvider.autoDispose<List<Company>>(
  (ref) => ref.watch(companyRepositoryProvider).watchAll(),
);

final companyProvider = StreamProvider.autoDispose.family<Company?, String>(
  (ref, id) => ref.watch(companyRepositoryProvider).watch(id),
);

final companyLogoProvider = StreamProvider.autoDispose
    .family<Uint8List?, String>(
      (ref, id) => ref.watch(companyRepositoryProvider).watchLogo(id),
    );

class FirebaseCompanyRepository implements CompanyRepository {
  const FirebaseCompanyRepository(this._db, this._api);

  final FirebaseFirestore _db;
  final ApiClient _api;

  CollectionReference<Map<String, dynamic>> get _companies =>
      _db.collection('companies');

  @override
  Stream<List<Company>> watchAll() => _companies
      .orderBy('name')
      .snapshots()
      .map((s) => [for (final d in s.docs) ?Company.fromMap(d.id, d.data())]);

  @override
  Stream<Company?> watch(String id) => _companies
      .doc(id)
      .snapshots()
      .where((d) => d.exists || !d.metadata.isFromCache)
      .map((d) => Company.fromMap(d.id, d.data()));

  @override
  Stream<Uint8List?> watchLogo(String id) => _companies
      .doc(id)
      .collection('assets')
      .doc('logo')
      .snapshots()
      .map((d) => (d.data()?['data'] as Blob?)?.bytes);

  @override
  Future<void> save(
    String id, {
    required String name,
    required List<CompanyRole> roles,
    required List<NamedItem> groups,
    required List<NamedItem> jobTypes,
  }) => _api.call('saveCompany', {
    'companyId': id,
    'name': name,
    'roles': [for (final r in roles) r.toJson()],
    'groups': [for (final g in groups) g.toJson()],
    'jobTypes': [for (final j in jobTypes) j.toJson()],
  });

  @override
  Future<Uint8List?> logoSource(String id) async {
    final doc = await _companies
        .doc(id)
        .collection('assets')
        .doc('logoSource')
        .get();
    return (doc.data()?['data'] as Blob?)?.bytes;
  }

  @override
  Future<void> saveLogo(String id, Uint8List? logo, {Uint8List? source}) =>
      _api.call('saveLogo', {
        'companyId': id,
        'logo': logo == null ? null : base64Encode(logo),
        'source': source == null ? null : base64Encode(source),
      });

  @override
  Future<String> create({
    required String name,
    required String code,
    required String managerName,
    required String username,
    required String password,
  }) async {
    final result = await _api.call('createCompany', {
      'name': name,
      'code': code,
      'managerName': managerName,
      'username': username,
      'password': password,
    });
    return result['username'] as String;
  }

  @override
  Future<void> setActive(String id, {required bool active}) =>
      _api.call('setCompanyActive', {'companyId': id, 'active': active});
}
