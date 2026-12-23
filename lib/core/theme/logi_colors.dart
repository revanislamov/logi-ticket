import 'package:material_ui/material_ui.dart';

import '../../features/tasks/domain/task_status.dart';

/// Bir statusun fon və mətn rəngi. Kontrast ən azı 7:1-dir (test yoxlayır).
@immutable
class StatusTone {
  const StatusTone(this.container, this.onContainer);

  final Color container;
  final Color onContainer;

  static StatusTone lerp(StatusTone a, StatusTone b, double t) => StatusTone(
    Color.lerp(a.container, b.container, t)!,
    Color.lerp(a.onContainer, b.onContainer, t)!,
  );
}

/// Logi Group rəng tokenləri. Widget-lər rəngi yalnız buradan götürür.
@immutable
class LogiColors extends ThemeExtension<LogiColors> {
  const LogiColors({
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.cable,
    required this.action,
    required this.onAction,
    required this.selected,
    required this.onSelected,
    required this.statuses,
  });

  /// Ekranın fonu.
  final Color canvas;

  /// Kart, menyu və giriş sahəsinin fonu.
  final Color surface;

  final Color ink;
  final Color inkMuted;
  final Color outline;

  /// Saat xəttindəki kabel.
  final Color cable;

  /// Brend qırmızısı: yalnız əsas addım düyməsi.
  final Color action;
  final Color onAction;

  /// Seçilmiş vəziyyət: gün, menyu bəndi.
  final Color selected;
  final Color onSelected;

  final Map<TaskStatus, StatusTone> statuses;

  StatusTone tone(TaskStatus status) => statuses[status]!;

  static const light = LogiColors(
    canvas: Color(0xFFE6E9ED),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF15181D),
    inkMuted: Color(0xFF4A515C),
    outline: Color(0xFF7A828E),
    cable: Color(0xFFB4BBC6),
    action: Color(0xFFC4122F),
    onAction: Color(0xFFFFFFFF),
    selected: Color(0xFF15181D),
    onSelected: Color(0xFFFFFFFF),
    statuses: {
      TaskStatus.fresh: StatusTone(Color(0xFFD3D9E1), Color(0xFF242B35)),
      TaskStatus.onWay: StatusTone(Color(0xFFBFDCF6), Color(0xFF08355C)),
      TaskStatus.inProgress: StatusTone(Color(0xFFFBDC92), Color(0xFF4A2E00)),
      TaskStatus.done: StatusTone(Color(0xFFBDE6CA), Color(0xFF0B3F22)),
      TaskStatus.blocked: StatusTone(Color(0xFFF3C5DE), Color(0xFF610B42)),
    },
  );

  static const dark = LogiColors(
    canvas: Color(0xFF15181D),
    surface: Color(0xFF23272E),
    ink: Color(0xFFF3F5F7),
    inkMuted: Color(0xFFBAC1CB),
    outline: Color(0xFF8A929E),
    cable: Color(0xFF505864),
    action: Color(0xFFD01F3B),
    onAction: Color(0xFFFFFFFF),
    selected: Color(0xFFF3F5F7),
    onSelected: Color(0xFF15181D),
    statuses: {
      TaskStatus.fresh: StatusTone(Color(0xFF39414C), Color(0xFFEEF1F4)),
      TaskStatus.onWay: StatusTone(Color(0xFF123C61), Color(0xFFD6EAFC)),
      TaskStatus.inProgress: StatusTone(Color(0xFF543A08), Color(0xFFFFE9B8)),
      TaskStatus.done: StatusTone(Color(0xFF16482B), Color(0xFFD3F4DE)),
      TaskStatus.blocked: StatusTone(Color(0xFF5B1C45), Color(0xFFFCDDEE)),
    },
  );

  @override
  LogiColors copyWith() => this;

  @override
  LogiColors lerp(LogiColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return LogiColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      outline: mix(outline, other.outline),
      cable: mix(cable, other.cable),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      selected: mix(selected, other.selected),
      onSelected: mix(onSelected, other.onSelected),
      statuses: {
        for (final s in TaskStatus.values)
          s: StatusTone.lerp(tone(s), other.tone(s), t),
      },
    );
  }
}
