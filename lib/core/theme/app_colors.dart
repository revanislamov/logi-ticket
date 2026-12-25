import 'package:material_ui/material_ui.dart';

import '../../features/tasks/domain/task_status.dart';

/// Bir statusun fon və mətn rəngi. Kontrast ən azı 7:1-dir (test yoxlayır).
@immutable
class StatusTone {
  const StatusTone(this.container, this.onContainer);

  final Color container;
  final Color onContainer;
}

/// Area Ticket rəng tokenləri: gecə qarası, ağ və limon yaşılı.
/// Widget-lər rəngi yalnız buradan götürür.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceHigh,
    required this.ink,
    required this.inkMuted,
    required this.outline,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.statuses,
  });

  /// Ekranın fonu.
  final Color canvas;

  /// Kart və menyu.
  final Color surface;

  /// Kartın içindəki sahə, seçilməmiş çip, giriş sahəsi.
  final Color surfaceHigh;

  final Color ink;
  final Color inkMuted;
  final Color outline;
  final Color divider;

  /// Limon yaşılı: əsas düymə və seçilmiş bənd. Üstündəki mətn həmişə qaradır.
  final Color accent;
  final Color onAccent;

  /// Təcili və gecikmiş iş.
  final Color danger;

  final Map<TaskStatus, StatusTone> statuses;

  StatusTone tone(TaskStatus status) => statuses[status]!;

  static const night = AppColors(
    canvas: Color(0xFF0B0B0C),
    surface: Color(0xFF18181A),
    surfaceHigh: Color(0xFF252528),
    ink: Color(0xFFFFFFFF),
    inkMuted: Color(0xFFB9B9C0),
    outline: Color(0xFF7C7C86),
    divider: Color(0xFF39393E),
    accent: Color(0xFFC8F53B),
    onAccent: Color(0xFF0B0B0C),
    danger: Color(0xFFFF9B8F),
    statuses: {
      TaskStatus.fresh: StatusTone(Color(0xFF38383D), Color(0xFFFFFFFF)),
      TaskStatus.onWay: StatusTone(Color(0xFF123C61), Color(0xFFD6EAFC)),
      TaskStatus.inProgress: StatusTone(Color(0xFF543A08), Color(0xFFFFE9B8)),
      TaskStatus.done: StatusTone(Color(0xFF16482B), Color(0xFFD3F4DE)),
      TaskStatus.blocked: StatusTone(Color(0xFF5B1C45), Color(0xFFFCDDEE)),
    },
  );

  // Tətbiqin bir teması var, keçid rəngi lazım olmur.
  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => this;
}
