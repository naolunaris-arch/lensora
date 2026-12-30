import 'package:flutter/material.dart';
import 'package:lensora/theme/app_colors.dart';
import 'package:lensora/theme/app_spacing.dart';
import 'package:lensora/theme/app_typography.dart';

/// Konfigurasi ThemeData tunggal Lensora FIXX Minimalist System (Mode Terang).
///
/// Memastikan nol drop shadow (`elevation: 0`, `shadowColor: Colors.transparent`)
/// dan 0% aksen biru di seluruh komponen Material.
abstract final class AppTheme {
  static ThemeData? _lightCache;

  static ThemeData get light => _lightCache ??= _buildLight();

  static ThemeData _buildLight() {
    const colorScheme = ColorScheme.light(
      primary: AppColors.emerald,
      primaryContainer: AppColors.emeraldSoft,
      onPrimaryContainer: AppColors.emeraldDeep,
      secondary: AppColors.ink,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.alabaster,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.warnFg,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.warnBg,
      onTertiaryContainer: AppColors.warnFg,
      error: AppColors.dangerFg,
      errorContainer: AppColors.dangerBg,
      onErrorContainer: AppColors.dangerFg,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderControl,
      outlineVariant: AppColors.hairline,
      shadow: Colors.transparent,
      scrim: Color(0x66111315),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.bgCanvas,
      canvasColor: AppColors.bgCanvas,
      shadowColor: Colors.transparent,
      splashColor: AppColors.emeraldSoft,
      highlightColor: AppColors.alabaster,
      focusColor: AppColors.emeraldSoft,
      dividerColor: AppColors.hairline,
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgCanvas,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: AppTypography.headingSection(),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSoftBg,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.card),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: AppTypography.bodyMedium(color: AppColors.white),
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.emerald;
          }
          return AppColors.white;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        side: const BorderSide(color: AppColors.borderControl, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return AppColors.white;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.emerald;
          }
          return AppColors.borderControl;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.emerald,
        selectionColor: AppColors.emeraldSoft,
        selectionHandleColor: AppColors.emerald,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayH1(),
        headlineMedium: AppTypography.headingH2(),
        titleMedium: AppTypography.headingSection(),
        bodyLarge: AppTypography.bodyMain(),
        bodyMedium: AppTypography.bodyMedium(),
        bodySmall: AppTypography.bodySmall(),
        labelLarge: AppTypography.labelButton(color: AppColors.textPrimary),
        labelSmall: AppTypography.captionMicro(),
      ),
    );
  }
}
