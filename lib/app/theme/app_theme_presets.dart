import 'package:flutter/material.dart';

import 'app_theme_config.dart';

class AppThemePresets {
  AppThemePresets._();

  /// Podomoro University LMS default palette (synced with lms-web).
  static const AppThemeConfig defaultTheme = AppThemeConfig(
    primary: Color(0xFF203468),
    secondary: Color(0xFFB19E6D),
    eventName: null,
  );

  static const AppThemeConfig ramadan = AppThemeConfig(
    primary: Color(0xFF0F766E),
    secondary: Color(0xFFD97706),
    eventName: 'ramadan',
  );

  static const AppThemeConfig independenceDay = AppThemeConfig(
    primary: Color(0xFFB91C1C),
    secondary: Color(0xFF334155),
    eventName: 'independence_day',
  );

  // Brand accent colors matching lms-web tailwind config
  static const Color primaryDark = Color(0xFF1A2A54);
  static const Color accentRed = Color(0xFFE11922);
  static const Color accentGold = Color(0xFFB19E6D);
}
