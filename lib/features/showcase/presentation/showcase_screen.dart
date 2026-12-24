import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/logi_theme.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/cable_timeline.dart';
import '../../../core/widgets/floating_nav.dart';
import '../../../core/widgets/logi_logo.dart';
import '../../../core/widgets/week_strip.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/domain/task_category.dart';
import '../../tasks/domain/task_status.dart';
import '../../tasks/presentation/task_card.dart';
import '../../tasks/presentation/task_flow_panel.dart';
import '../../tasks/presentation/task_visuals.dart';

/// Dizayn sisteminin nümunə ekranı. Məlumat saxtadır, tətbiq funksiyası deyil.
class ShowcaseScreen extends ConsumerStatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  ConsumerState<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends ConsumerState<ShowcaseScreen> {
  var _day = DateTime(2026, 12, 24);
  var _tab = 0;
  var _flow = TaskStatus.fresh;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    final samples = [
      (
        '09:00',
        l.sampleCheckupTitle,
        l.sampleCheckupPlace,
        TaskCategory.checkup,
        TaskStatus.blocked,
      ),
      (
        '11:00',
        l.sampleFireTitle,
        l.sampleFirePlace,
        TaskCategory.fireSystem,
        TaskStatus.inProgress,
      ),
      (
        '14:00',
        l.sampleCameraTitle,
        l.sampleCameraPlace,
        TaskCategory.camera,
        TaskStatus.onWay,
      ),
      (
        '16:30',
        l.sampleServerTitle,
        l.sampleServerPlace,
        TaskCategory.server,
        TaskStatus.fresh,
      ),
    ];

    final today = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.showcaseGreeting, style: context.text.titleMedium),
        const SizedBox(height: 8),
        Text(
          l.showcaseHeadline(samples.length),
          style: context.text.displayMedium,
        ),
        const SizedBox(height: 24),
        WeekStrip(selected: _day, onSelected: (d) => setState(() => _day = d)),
        const SizedBox(height: 24),
        CableTimeline(
          entries: [
            for (final (hour, title, place, category, status) in samples)
              CableEntry(
                hour: hour,
                icon: status.icon,
                tone: context.logi.tone(status),
                child: TaskCard(
                  title: title,
                  place: place,
                  category: category,
                  status: status,
                ),
              ),
          ],
        ),
      ],
    );

    final components = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LogiSize.section,
      children: [
        _Section(
          l.showcaseFlow,
          TaskFlowPanel(
            status: _flow,
            onChanged: (s) => setState(() => _flow = s),
          ),
        ),
        _Section(
          l.showcaseStatuses,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in TaskStatus.values) StatusBadge(s)],
          ),
        ),
        _Section(
          l.showcaseIcons,
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              for (final c in TaskCategory.values)
                SizedBox(
                  width: 92,
                  child: Column(
                    spacing: 8,
                    children: [
                      CategoryIcon(c, size: 40),
                      Text(
                        c.label(l),
                        textAlign: TextAlign.center,
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        _Section(
          l.showcaseNote,
          TextField(
            minLines: 3,
            maxLines: 6,
            style: context.text.bodyLarge,
            decoration: InputDecoration(hintText: l.showcaseNoteHint),
          ),
        ),
      ],
    );

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            LogiSize.gutter,
            12,
            LogiSize.gutter,
            128,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: LogiSize.maxContent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const LogiLogo(),
                      const Spacer(),
                      IconButton(
                        tooltip: l.themeToggle,
                        icon: const Icon(Icons.contrast),
                        onPressed: () => ref
                            .read(themeModeProvider.notifier)
                            .toggle(Theme.of(context).brightness),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, box) => box.maxWidth < 840
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: LogiSize.section,
                            children: [today, components],
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 56,
                            children: [
                              Expanded(flex: 6, child: today),
                              Expanded(flex: 5, child: components),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          LogiSize.gutter,
          0,
          LogiSize.gutter,
          16,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FloatingNav(
                index: _tab,
                onSelected: (i) => setState(() => _tab = i),
                items: [
                  FloatingNavItem(Icons.checklist, l.navTasks),
                  FloatingNavItem(Icons.calendar_today_outlined, l.navCalendar),
                  FloatingNavItem(Icons.chat_bubble_outline, l.navChat),
                  FloatingNavItem(Icons.person_outline, l.navProfile),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Text(title, style: context.text.headlineMedium),
      child,
    ],
  );
}
