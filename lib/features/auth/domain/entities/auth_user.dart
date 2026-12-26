import '../../../../shared/models/user_role.dart';

class AuthUser {
  final String id;
  final String name;
  final String email;
  final String? photo;
  final UserRole role;
  final String? program;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photo,
    this.program,
  });
}
