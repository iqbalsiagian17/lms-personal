import 'package:flutter/material.dart';

class AppThemeConfig {
  final Color primary;
  final Color secondary;
  final String? eventName;
  final ThemeMode themeMode;

  const AppThemeConfig({
    required this.primary,
    required this.secondary,
    this.eventName,
    this.themeMode = ThemeMode.light,
  });

  AppThemeConfig copyWith({
    Color? primary,
    Color? secondary,
    String? eventName,
    ThemeMode? themeMode,
  }) {
    return AppThemeConfig(
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      eventName: eventName ?? this.eventName,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'primary': _colorToHex(primary),
      'secondary': _colorToHex(secondary),
      'event_name': eventName,
      'theme_mode': themeMode.name,
    };
  }

  factory AppThemeConfig.fromJson(Map<String, dynamic> json) {
    return AppThemeConfig(
      primary: _hexToColor(json['primary'] as String? ?? '#203468'),
      secondary: _hexToColor(json['secondary'] as String? ?? '#B19E6D'),
      eventName: json['event_name'] as String?,
      themeMode: switch (json['theme_mode'] as String?) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      },
    );
  }

  static String _colorToHex(Color color) {
    final argb = color.toARGB32();
    return '#${argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  static Color _hexToColor(String hex) {
    final sanitized = hex.replaceFirst('#', '');
    final value = sanitized.length == 6 ? 'FF$sanitized' : sanitized;
    return Color(int.parse(value, radix: 16));
  }
}
