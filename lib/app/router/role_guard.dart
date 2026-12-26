import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../shared/models/user_role.dart';
import 'route_names.dart';

String? resolveRoleRedirect({
  required AuthState authState,
  required String location,
}) {
  final isLoggingIn = location == RouteNames.login;

  if (!authState.isAuthenticated) {
    return isLoggingIn ? null : RouteNames.login;
  }

  final role = authState.user!.role;
  final homePath = switch (role) {
    UserRole.student => RouteNames.studentDashboard,
    UserRole.lecturer => RouteNames.lecturerDashboard,
  };

  if (isLoggingIn) return homePath;

  if (role == UserRole.student && location.startsWith('/lecturer')) {
    return RouteNames.studentDashboard;
  }

  if (role == UserRole.lecturer && location.startsWith('/student')) {
    return RouteNames.lecturerDashboard;
  }

  return null;
}
