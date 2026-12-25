import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/submit.dart';
import '../../../l10n/app_localizations.dart';
import '../data/reports_repository.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  // Hər açılışda yenidən hesablanır: tətbiq aylarla açıq qala bilər.
  final _now = DateTime.now();
  late var _month = DateTime(_now.year, _now.month);

  String get _key =>
      '${_month.year}-${_month.month.toString().padLeft(2, '0')}';

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  /// Excel-ə birbaşa yapışdırılan cədvəl.
  Future<void> _copy(AppLocalizations l, MonthlyReport report) async {
    final lines = [
      [
        l.reportWorker,
        l.reportDone,
        l.reportAverage,
        l.reportOpen,
        l.reportBlocked,
      ],
      for (final r in report.rows)
        [r.name, r.done, r.averageMinutes ?? '', r.open, r.blocked],
    ];
    await Clipboard.setData(
      ClipboardData(text: lines.map((row) => row.join('\t')).join('\n')),
    );
    if (mounted) showNote(context, l.reportCopied);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final report = ref.watch(monthlyReportProvider(_key));
    final isCurrent = _month.year == _now.year && _month.month == _now.month;
    return PageFrame(
      title: l.reportTitle,
      fallback: '/menu',
      maxWidth: 800,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l.monthPrevious,
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _move(-1),
              ),
              Expanded(
                child: Text(
                  monthName(context, _month),
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l.monthNext,
                icon: const Icon(Icons.chevron_right),
                onPressed: isCurrent ? null : () => _move(1),
              ),
            ],
          ),
          ...switch (report) {
            AsyncValue(:final value?) => [
              _Totals(value),
              for (final row in value.rows) _WorkerRow(row),
              if (value.rows.isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: Text(l.reportCopy),
                  onPressed: () => _copy(l, value),
                ),
            ],
            AsyncError(:final error) => [
              ErrorNotice(
                (error is AppFailure ? error : AppFailure.unknown).message(l),
              ),
              OutlinedButton(
                onPressed: () => ref.invalidate(monthlyReportProvider(_key)),
                child: Text(l.retry),
              ),
            ],
            _ => const [Loading()],
          },
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.report);

  final MonthlyReport report;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    Widget cell(String label, int value, {bool strong = false}) => Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: strong ? c.accentSoft : c.surface,
          borderRadius: BorderRadius.circular(AppSize.cardRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                '$value',
                style: context.text.displayMedium!.copyWith(
                  color: strong ? c.onAccentSoft : c.ink,
                ),
              ),
              Text(
                label,
                style: context.text.bodyMedium!.copyWith(
                  color: strong ? c.onAccentSoft : c.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Column(
      spacing: 8,
      children: [
        IntrinsicHeight(
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cell(l.reportDone, report.done, strong: true),
              cell(l.reportCreated, report.created),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cell(l.reportOpenNow, report.open),
              cell(l.reportBlockedNow, report.blocked),
              cell(l.reportLate, report.late),
            ],
          ),
        ),
      ],
    );
  }
}

class _WorkerRow extends StatelessWidget {
  const _WorkerRow(this.row);

  final ReportRow row;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Panel(
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(row.name, style: context.text.titleMedium),
                Text(
                  [
                    if (row.averageMinutes != null)
                      l.reportAverageValue(duration(l, row.averageMinutes)),
                    l.reportOpenValue(row.open),
                    if (row.blocked > 0) l.reportBlockedValue(row.blocked),
                  ].join(' · '),
                  style: context.text.bodyMedium!.copyWith(
                    color: context.colors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${row.done}', style: context.text.headlineMedium),
              Text(l.reportDone, style: context.text.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}
