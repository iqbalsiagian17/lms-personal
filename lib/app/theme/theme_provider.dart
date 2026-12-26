import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_storage.dart';
import 'app_theme_config.dart';
import 'app_theme_presets.dart';

final themeProvider = NotifierProvider<ThemeController, AppThemeConfig>(
  ThemeController.new,
);

class ThemeController extends Notifier<AppThemeConfig> {
  static const String _cacheKey = 'app_theme_config';

  @override
  AppThemeConfig build() {
    _loadCachedTheme();
    return AppThemePresets.defaultTheme;
  }

  Future<void> _loadCachedTheme() async {
    final storage = ref.read(localStorageProvider);
    final raw = await storage.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      state = AppThemeConfig.fromJson(json);
    } catch (_) {
      // Abaikan cache rusak dan tetap gunakan tema default.
    }
  }

  Future<void> applyConfig(AppThemeConfig config) async {
    state = config;
    final storage = ref.read(localStorageProvider);
    await storage.setString(_cacheKey, jsonEncode(config.toJson()));
  }

  Future<void> applyEventJson(Map<String, dynamic> json) async {
    await applyConfig(AppThemeConfig.fromJson(json));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await applyConfig(state.copyWith(themeMode: mode));
  }

  Future<void> resetToDefault() async {
    await applyConfig(AppThemePresets.defaultTheme);
  }
}
