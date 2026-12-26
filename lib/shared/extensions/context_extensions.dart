import 'package:flutter/material.dart';

import '../../app/theme/app_color_extension.dart';

extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppColorExtension get appColors =>
      Theme.of(this).extension<AppColorExtension>() ??
      AppColorExtension(
        primary: colorScheme.primary,
        secondary: colorScheme.secondary,
        success: const Color(0xFF16A34A),
        warning: const Color(0xFFD97706),
        info: const Color(0xFF0284C7),
        surfaceMuted: colorScheme.surfaceContainerHighest,
      );
}
