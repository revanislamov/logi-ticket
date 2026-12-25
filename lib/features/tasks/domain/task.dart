import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/location/location.dart';
import '../../auth/domain/app_user.dart';
import '../../company/domain/company.dart';
import 'task_status.dart';

DateTime? _time(Object? value) => value is Timestamp ? value.toDate() : null;

@immutable
class Task {
  const Task({
    required this.id,
    required this.number,
    required this.text,
    required this.status,
    required this.createdBy,
    this.customerId,
    this.customerName = '',
    this.phone = '',
    this.address = '',
    this.jobTypeId,
    this.jobType = '',
    this.urgent = false,
    this.dueAt,
    this.groupId,
    this.assigneeIds = const [],
    this.createdAt,
    this.startedAt,
    this.doneAt,
    this.lastNote = '',
  });

  static Task? fromMap(String id, Map<String, dynamic>? data) => switch (data) {
    {
      'number': final int number,
      'text': final String text,
      'status': final String status,
      'createdBy': final String createdBy,
    }
        when TaskStatus.values.any((s) => s.name == status) =>
      Task(
        id: id,
        number: number,
        text: text,
        status: TaskStatus.values.byName(status),
        createdBy: createdBy,
        customerId: data['customerId'] as String?,
        customerName: data['customerName'] as String? ?? '',
        phone: data['phone'] as String? ?? '',
        address: data['address'] as String? ?? '',
        jobTypeId: data['jobTypeId'] as String?,
        jobType: data['jobType'] as String? ?? '',
        urgent: data['urgent'] == true,
        dueAt: _time(data['dueAt']),
        groupId: data['groupId'] as String?,
        assigneeIds: [
          for (final uid in data['assigneeIds'] as List? ?? const [])
            if (uid is String) uid,
        ],
        createdAt: _time(data['createdAt']),
        startedAt: _time(data['startedAt']),
        doneAt: _time(data['doneAt']),
        lastNote: data['lastNote'] as String? ?? '',
      ),
    _ => null,
  };

  final String id;
  final int number;
  final String text;
  final TaskStatus status;
  final String createdBy;
  final String? customerId;
  final String customerName;
  final String phone;
  final String address;
  final String? jobTypeId;
  final String jobType;
  final bool urgent;
  final DateTime? dueAt;
  final String? groupId;
  final List<String> assigneeIds;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? doneAt;
  final String lastNote;

  bool get isOpen => status != TaskStatus.done;
  bool isLate(DateTime now) => isOpen && dueAt != null && dueAt!.isBefore(now);

  /// Axtarış: mətn, müştəri, ünvan, iş növü və ya nömrə.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        [
          '№$number',
          text,
          customerName,
          address,
          jobType,
        ].any((s) => s.toLowerCase().contains(q));
  }

  // Düymələri göstərmək üçündür. Əsl yoxlama serverdədir
  // (`server/src/tasks.js`: canEdit, canWork).
  bool _leadBy(AppUser user) =>
      user.level == AccessLevel.lead &&
      groupId != null &&
      user.groupId == groupId;

  bool canEdit(AppUser user) =>
      user.isManager || createdBy == user.uid || _leadBy(user);

  bool canWork(AppUser user) => user.isManager || _leadBy(user) || isFor(user);

  /// İş bu işçiyə və ya onun qrupuna verilib.
  bool isFor(AppUser user) =>
      assigneeIds.contains(user.uid) ||
      (assigneeIds.isEmpty && groupId != null && user.groupId == groupId);
}

/// Yaradılan və ya dəyişdirilən tapşırığın sahələri.
@immutable
class TaskDraft {
  const TaskDraft({
    required this.text,
    this.customerId,
    this.customerName = '',
    this.phone = '',
    this.address = '',
    this.jobTypeId,
    this.urgent = false,
    this.dueAt,
    this.groupId,
    this.assigneeIds = const [],
  });

  final String text;
  final String? customerId;
  final String customerName;
  final String phone;
  final String address;
  final String? jobTypeId;
  final bool urgent;
  final DateTime? dueAt;
  final String? groupId;
  final List<String> assigneeIds;

  Map<String, Object?> toJson() => {
    'text': text,
    'customerId': customerId,
    'customerName': customerName,
    'phone': phone,
    'address': address,
    'jobTypeId': jobTypeId,
    'urgent': urgent,
    'dueAt': dueAt?.millisecondsSinceEpoch,
    'groupId': groupId,
    'assigneeIds': assigneeIds,
  };
}

/// Tapşırığın gedişindəki bir addım: kim, nə vaxt, qeyd və şəkillər.
@immutable
class TaskEvent {
  const TaskEvent({
    required this.type,
    required this.by,
    this.note = '',
    this.photoIds = const [],
    this.location,
    this.at,
  });

  static TaskEvent? fromMap(Map<String, dynamic> data) => switch (data) {
    {'type': final String type, 'by': final String by} => TaskEvent(
      type: type,
      by: by,
      note: data['note'] as String? ?? '',
      photoIds: [
        for (final id in data['photoIds'] as List? ?? const [])
          if (id is String) id,
      ],
      location: SitePoint.fromMap(data['location']),
      at: _time(data['at']),
    ),
    _ => null,
  };

  /// `created`, `updated`, `returned` və ya status adı.
  final String type;
  final String by;
  final String note;
  final List<String> photoIds;

  /// "Başladım" anında işçinin yeri.
  final SitePoint? location;
  final DateTime? at;
}
