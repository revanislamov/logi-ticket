import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Ölçü tokenləri (dp).
abstract final class AppSize {
  static const double gutter = 16;
  static const double gap = 12;
  static const double section = 32;

  /// Əlcəklə basmaq üçün: ikinci dərəcəli düymə və menyu bəndi.
  static const double touch = 56;

  /// Əsas addım düyməsi.
  static const double step = 60;

  static const double cardRadius = 24;
  static const double fieldRadius = 16;
  static const double maxContent = 1120;
}

abstract final class AppTheme {
  static final ThemeData night = _build(AppColors.night, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: brightness,
        ).copyWith(
          primary: c.accent,
          onPrimary: c.onAccent,
          surface: c.sheet,
          onSurface: c.ink,
          onSurfaceVariant: c.inkMuted,
          outline: c.outline,
        );

    TextStyle style(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
      Color? color,
    ]) => TextStyle(
      fontFamily: 'Onest',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: color ?? c.ink,
    );

    final text = TextTheme(
      displayMedium: style(34, FontWeight.w500, 1.1, -1),
      headlineMedium: style(24, FontWeight.w500, 1.2, -0.5),
      titleLarge: style(19, FontWeight.w500, 1.3, -0.2),
      titleMedium: style(16, FontWeight.w500, 1.35),
      // Tapşırığın yazısı: kartda və səhifəsində.
      titleSmall: style(17, FontWeight.w400, 1.45, 0, c.inkSoft),
      bodyLarge: style(16, FontWeight.w400, 1.45, 0, c.inkSoft),
      bodyMedium: style(15, FontWeight.w400, 1.4, 0, c.inkSoft),
      labelLarge: style(17, FontWeight.w600, 1.2),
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
          minimumSize: const Size(AppSize.touch, AppSize.step),
          shape: pill,
          textStyle: text.labelLarge,
          iconSize: 26,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSize.touch, AppSize.step),
          shape: pill,
          foregroundColor: c.ink,
          side: BorderSide(color: c.outline, width: 1.5),
          textStyle: text.labelLarge,
          iconSize: 26,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSize.touch),
          foregroundColor: c.ink,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.onAccentSoft),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accentSoft
              : c.surfaceHigh,
        ),
        iconTheme: IconThemeData(color: c.inkMuted, size: 20),
        labelStyle: text.labelMedium!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? c.onAccentSoft : c.ink,
          ),
        ),
        checkmarkColor: c.onAccentSoft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        shape: pill,
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? c.onAccentSoft
                : Colors.transparent,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSize.fieldRadius),
          side: BorderSide(color: c.edge),
        ),
        contentTextStyle: text.bodyLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.sheet,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.outline,
        constraints: const BoxConstraints(maxWidth: 640),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.sheet,
        titleTextStyle: text.headlineMedium,
        contentTextStyle: text.bodyLarge,
      ),
      dividerTheme: DividerThemeData(color: c.divider, space: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.onAccent : c.inkMuted,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surfaceHigh,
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
          borderRadius: BorderRadius.circular(AppSize.fieldRadius),
          borderSide: BorderSide(color: c.outline),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.fieldRadius),
          borderSide: BorderSide(color: c.ink, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.fieldRadius),
          borderSide: BorderSide(color: c.ink, width: 3),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSize.fieldRadius),
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
