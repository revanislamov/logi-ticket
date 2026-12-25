import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';

@immutable
class ReportRow {
  const ReportRow({
    required this.name,
    required this.done,
    required this.open,
    required this.blocked,
    required this.averageMinutes,
  });

  final String name;
  final int done;
  final int open;
  final int blocked;

  /// "Başladım"dan "Bitdi"yə qədər orta vaxt, ölçülməyibsə `null`.
  final int? averageMinutes;
}

@immutable
class MonthlyReport {
  const MonthlyReport({
    required this.created,
    required this.done,
    required this.late,
    required this.open,
    required this.blocked,
    required this.rows,
  });

  factory MonthlyReport.fromMap(Map<String, dynamic> data) {
    int number(Map<Object?, Object?> from, String key) =>
        (from[key] as num?)?.toInt() ?? 0;
    return MonthlyReport(
      created: number(data, 'created'),
      done: number(data, 'done'),
      late: number(data, 'late'),
      open: number(data, 'open'),
      blocked: number(data, 'blocked'),
      rows: [
        for (final row in data['rows'] as List? ?? const [])
          if (row is Map)
            ReportRow(
              name: '${row['name']}',
              done: number(row, 'done'),
              open: number(row, 'open'),
              blocked: number(row, 'blocked'),
              averageMinutes: (row['averageMinutes'] as num?)?.toInt(),
            ),
      ],
    );
  }

  final int created;
  final int done;
  final int late;
  final int open;
  final int blocked;
  final List<ReportRow> rows;
}

/// Ay `2026-12` formatındadır.
final monthlyReportProvider = FutureProvider.autoDispose
    .family<MonthlyReport, String>(
      (ref, month) async => MonthlyReport.fromMap(
        await ref.watch(apiClientProvider).call('monthlyReport', {
          'month': month,
        }),
      ),
      retry: (_, _) => null,
    );
