import 'package:material_ui/material_ui.dart';

import '../../features/tasks/domain/task_status.dart';

/// Bir statusun fon və mətn rəngi. Kontrast ən azı 7:1-dir (test yoxlayır).
@immutable
class StatusTone {
  const StatusTone(this.container, this.onContainer);

  final Color container;
  final Color onContainer;
}

/// Area Ticket rəng tokenləri: kömür rəngi, yumşaq ağ və limon yaşılı.
/// Kartlar şəffafdır, arxasında `Backdrop` görünür.
/// Widget-lər rəngi yalnız buradan götürür.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.glowWarm,
    required this.glowCool,
    required this.surface,
    required this.surfaceHigh,
    required this.edge,
    required this.nav,
    required this.sheet,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.outline,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.danger,
    required this.statuses,
  });

  /// Ekranın fonu.
  final Color canvas;

  /// Fondakı iki zəif işıq (`Backdrop`).
  final Color glowWarm;
  final Color glowCool;

  /// Şəffaf kart.
  final Color surface;

  /// Şəffaf giriş sahəsi, seçilməmiş çip, dairəvi düymə.
  final Color surfaceHigh;

  /// Şəffaf kartın nazik kənarı.
  final Color edge;

  /// Üzən menyu, arxası bulanıqdır.
  final Color nav;

  /// Pəncərə, dialoq və şəklin üstündəki düymə: şəffaf deyil.
  final Color sheet;

  /// Başlıq, düymə və ikon.
  final Color ink;

  /// Uzun mətn və tapşırığın yazısı. Göz yorulmasın deyə sakitdir.
  final Color inkSoft;
  final Color inkMuted;
  final Color outline;
  final Color divider;

  /// Limon yaşılı: yalnız əsas addım və sayğac. Üstündəki mətn həmişə qaradır.
  final Color accent;
  final Color onAccent;

  /// Sakit limon: seçilmiş bənd və öz mesajım. Üstündə `onAccentSoft`.
  final Color accentSoft;
  final Color onAccentSoft;

  /// Təcili və gecikmiş iş.
  final Color danger;

  final Map<TaskStatus, StatusTone> statuses;

  StatusTone tone(TaskStatus status) => statuses[status]!;

  static const night = AppColors(
    canvas: Color(0xFF121316),
    glowWarm: Color(0xFF181B15),
    glowCool: Color(0xFF161A20),
    surface: Color(0x0FFFFFFF),
    surfaceHigh: Color(0x17FFFFFF),
    edge: Color(0x1AFFFFFF),
    nav: Color(0xCC1D1E22),
    sheet: Color(0xFF1A1B1E),
    ink: Color(0xFFE8E8EC),
    inkSoft: Color(0xFFCDCDD4),
    inkMuted: Color(0xFFBEBEC6),
    outline: Color(0xFF7C7C86),
    divider: Color(0x26FFFFFF),
    accent: Color(0xFFBFE552),
    onAccent: Color(0xFF0B0B0C),
    accentSoft: Color(0xFF283019),
    onAccentSoft: Color(0xFFD3E99A),
    danger: Color(0xFFFFA69B),
    statuses: {
      TaskStatus.fresh: StatusTone(Color(0xFF303035), Color(0xFFE8E8EC)),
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
