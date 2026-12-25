import 'package:flutter/foundation.dart';

@immutable
class Customer {
  const Customer({
    required this.id,
    required this.name,
    this.phone = '',
    this.address = '',
    this.note = '',
  });

  static Customer? fromMap(String id, Map<String, dynamic> data) =>
      switch (data) {
        {'name': final String name} => Customer(
          id: id,
          name: name,
          phone: data['phone'] as String? ?? '',
          address: data['address'] as String? ?? '',
          note: data['note'] as String? ?? '',
        ),
        _ => null,
      };

  final String id;
  final String name;
  final String phone;
  final String address;
  final String note;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        name.toLowerCase().contains(q) ||
        phone.contains(q) ||
        address.toLowerCase().contains(q);
  }
}
