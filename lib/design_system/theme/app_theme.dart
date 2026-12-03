import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

abstract final class AppTheme {
  static ThemeData dark({required bool isArabic}) =>
      _build(Brightness.dark, isArabic);

  static ThemeData light({required bool isArabic}) =>
      _build(Brightness.light, isArabic);

  static ThemeData _build(Brightness brightness, bool isArabic) {
    final isDark = brightness == Brightness.dark;
    final outline = isDark ? AppColors.darkBorder : AppColors.lightBorderStrong;

    final scheme = ColorScheme(
      brightness: brightness,
      // Dark: Electric Mint + obsidian text. Light: Pitch Emerald + white text.
      primary: isDark ? AppColors.electricMint : AppColors.pitchEmerald,
      onPrimary: isDark ? AppColors.obsidian : Colors.white,
      secondary: AppColors.pitchEmerald,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: isDark ? AppColors.navy : Colors.white,
      onSurface: isDark ? AppColors.pearl : AppColors.ink,
      outline: outline,
    );

    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? AppColors.obsidian : AppColors.pearl,
    );

    final textTheme = AppTypography.textTheme(
      base.textTheme,
      isArabic: isArabic,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    OutlineInputBorder inputBorder(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c, width: w),
        );

    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md));
    const minSize = Size(64, AppSpacing.minTouch);
    final label = textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: 16,
    );
    const buttonPadding =
        EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.lg);

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.obsidian : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: scheme.onSurface,
        titleTextStyle:
            textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      dividerColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.navyElevated : Colors.white,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.slate400),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.error),
        border: inputBorder(outline),
        enabledBorder: inputBorder(outline),
        focusedBorder: inputBorder(scheme.primary, 1.5),
        errorBorder: inputBorder(AppColors.error, 1.5),
        focusedErrorBorder: inputBorder(AppColors.error, 2),
        disabledBorder: inputBorder(outline.withAlpha(120)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minSize,
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minSize,
          shape: buttonShape,
          padding: buttonPadding,
          foregroundColor: scheme.onSurface,
          backgroundColor: isDark ? Colors.transparent : Colors.white,
          side: BorderSide(color: outline, width: 1.5),
          textStyle: label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minSize,
          shape: buttonShape,
          foregroundColor: scheme.primary,
          textStyle: label,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.navyElevated : AppColors.ink,
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: AppColors.pearl),
      ),
    );
  }
}
