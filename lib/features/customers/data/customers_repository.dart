import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/customer.dart';

abstract interface class CustomersRepository {
  Stream<List<Customer>> watch(String companyId);

  /// `id` boşdursa, yeni müştəri yaradır. ID-ni qaytarır.
  Future<String> save({
    String? id,
    required String name,
    required String phone,
    required String address,
    required String note,
  });
}

final customersRepositoryProvider = Provider<CustomersRepository>(
  (ref) => FirebaseCustomersRepository(
    FirebaseFirestore.instance,
    ref.watch(apiClientProvider),
  ),
);

/// Müştəri bazası yalnız tapşırıq yarada bilənə açıqdır.
final customersProvider = StreamProvider.autoDispose<List<Customer>>((ref) {
  final (companyId, allowed) = ref.watch(
    currentUserProvider.select((u) => (u?.companyId, u?.canCreate ?? false)),
  );
  if (companyId == null || !allowed) return Stream.value(const []);
  return ref.watch(customersRepositoryProvider).watch(companyId);
});

class FirebaseCustomersRepository implements CustomersRepository {
  const FirebaseCustomersRepository(this._db, this._api);

  final FirebaseFirestore _db;
  final ApiClient _api;

  @override
  Stream<List<Customer>> watch(String companyId) => _db
      .collection('companies')
      .doc(companyId)
      .collection('customers')
      .orderBy('name')
      .snapshots()
      .map((s) => [for (final d in s.docs) ?Customer.fromMap(d.id, d.data())]);

  @override
  Future<String> save({
    String? id,
    required String name,
    required String phone,
    required String address,
    required String note,
  }) async {
    final result = await _api.call('saveCustomer', {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'note': note,
    });
    return result['id'] as String;
  }
}
