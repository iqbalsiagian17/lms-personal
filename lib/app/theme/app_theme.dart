import 'package:flutter/material.dart';

import 'app_color_extension.dart';
import 'app_spacing.dart';
import 'app_theme_config.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light(AppThemeConfig config) => _build(config, Brightness.light);

  static ThemeData dark(AppThemeConfig config) => _build(config, Brightness.dark);

  static ThemeData _build(AppThemeConfig config, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final seeded = ColorScheme.fromSeed(
      seedColor: config.primary,
      secondary: config.secondary,
      brightness: brightness,
    );
    // Keep exact brand primary color (#203468) instead of tonal-shifted seed.
    final colorScheme = seeded.copyWith(
      primary: isDark ? seeded.primary : config.primary,
      onPrimary: isDark ? seeded.onPrimary : Colors.white,
      secondary: config.secondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: AppTypography.textTheme(colorScheme),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      extensions: [
        AppColorExtension(
          primary: colorScheme.primary,
          secondary: colorScheme.secondary,
          success: const Color(0xFF16A34A),
          warning: const Color(0xFFD97706),
          info: const Color(0xFF0284C7),
          surfaceMuted: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        ),
      ],
    );
  }
}
