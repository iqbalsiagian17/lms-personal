import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

class LmsApp extends ConsumerWidget {
  const LmsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'LMS Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(themeConfig),
      darkTheme: AppTheme.dark(themeConfig),
      themeMode: themeConfig.themeMode,
      routerConfig: router,
    );
  }
}
