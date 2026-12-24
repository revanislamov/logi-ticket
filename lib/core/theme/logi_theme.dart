import 'package:material_ui/material_ui.dart';

import 'logi_colors.dart';

/// Ölçü tokenləri (dp).
abstract final class LogiSize {
  /// 360dp ekranda həftənin hər gününə tam 48dp qalır.
  static const double gutter = 12;
  static const double gap = 12;
  static const double section = 36;

  /// Əlcəklə basmaq üçün: ikinci dərəcəli düymə və menyu bəndi.
  static const double touch = 56;

  /// Əsas addım düyməsi.
  static const double step = 68;

  static const double cardRadius = 32;
  static const double fieldRadius = 20;
  static const double maxContent = 1120;
}

abstract final class LogiTheme {
  static final ThemeData light = _build(LogiColors.light, Brightness.light);
  static final ThemeData dark = _build(LogiColors.dark, Brightness.dark);

  static ThemeData _build(LogiColors c, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.action,
          brightness: brightness,
        ).copyWith(
          primary: c.action,
          onPrimary: c.onAction,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.inkMuted,
          outline: c.outline,
        );

    TextStyle style(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
    ]) => TextStyle(
      fontFamily: 'Onest',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: c.ink,
    );

    final text = TextTheme(
      displayMedium: style(42, FontWeight.w300, 1.08, -1.2),
      headlineMedium: style(28, FontWeight.w300, 1.15, -0.6),
      titleLarge: style(22, FontWeight.w400, 1.2, -0.3),
      titleMedium: style(17, FontWeight.w500, 1.3),
      bodyLarge: style(17, FontWeight.w400, 1.45),
      bodyMedium: style(15, FontWeight.w400, 1.4),
      labelLarge: style(18, FontWeight.w600, 1.2),
      labelMedium: style(14, FontWeight.w600, 1.2),
      labelSmall: style(13, FontWeight.w500, 1.2),
    );

    const pill = StadiumBorder();
    return ThemeData(
      brightness: brightness,
      // Masaüstündə də düymələr tam ölçüdə qalsın.
      visualDensity: VisualDensity.standard,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      fontFamily: 'Onest',
      textTheme: text,
      extensions: [c],
      iconTheme: IconThemeData(color: c.ink, size: 24),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(LogiSize.touch, LogiSize.step),
          shape: pill,
          textStyle: text.labelLarge,
          iconSize: 26,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(LogiSize.touch, LogiSize.step),
          shape: pill,
          foregroundColor: c.ink,
          side: BorderSide(color: c.ink, width: 2),
          textStyle: text.labelLarge,
          iconSize: 26,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(LogiSize.touch),
          backgroundColor: c.surface,
          foregroundColor: c.ink,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.selected : c.surface,
        ),
        labelStyle: text.labelMedium!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? c.onSelected : c.ink,
          ),
        ),
        checkmarkColor: c.onSelected,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        shape: pill,
        side: BorderSide.none,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.selected,
        contentTextStyle: text.bodyLarge!.copyWith(color: c.onSelected),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.all(20),
        labelStyle: text.bodyLarge!.copyWith(color: c.inkMuted),
        floatingLabelStyle: text.bodyLarge!.copyWith(color: c.ink),
        helperStyle: text.bodyMedium!.copyWith(color: c.inkMuted),
        helperMaxLines: 3,
        errorStyle: text.bodyMedium!.copyWith(
          color: c.ink,
          fontWeight: FontWeight.w600,
        ),
        errorMaxLines: 3,
        hintStyle: text.bodyLarge!.copyWith(color: c.inkMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LogiSize.fieldRadius),
          borderSide: BorderSide(color: c.outline),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LogiSize.fieldRadius),
          borderSide: BorderSide(color: c.ink, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LogiSize.fieldRadius),
          borderSide: BorderSide(color: c.ink, width: 3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LogiSize.fieldRadius),
          borderSide: BorderSide(color: c.ink, width: 2),
        ),
      ),
    );
  }
}

extension LogiThemeContext on BuildContext {
  LogiColors get logi => Theme.of(this).extension<LogiColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
