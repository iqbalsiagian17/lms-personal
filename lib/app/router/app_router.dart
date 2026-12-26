import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/lecturer/dashboard/presentation/lecturer_shell.dart';
import '../../features/student/dashboard/presentation/student_shell.dart';
import 'role_guard.dart';
import 'route_names.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  // Only re-evaluate redirects when authentication state actually changes
  // (never recreate GoRouter on loading/error updates so form state persists).
  ref.listen<AuthState>(authProvider, (previous, next) {
    final prevAuth = previous?.isAuthenticated ?? false;
    final prevRole = previous?.user?.role;
    if (prevAuth != next.isAuthenticated || prevRole != next.user?.role) {
      refreshNotifier.refresh();
    }
  });

  final router = GoRouter(
    initialLocation: RouteNames.login,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => resolveRoleRedirect(
      authState: ref.read(authProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.lecturerDashboard,
        builder: (context, state) => const LecturerShell(),
      ),
      GoRoute(
        path: RouteNames.studentDashboard,
        builder: (context, state) => const StudentShell(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
