import '../../../../shared/models/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<Result<AuthUser>> login({
    required String username,
    required String password,
  });

  Future<Result<void>> logout();

  Future<Result<AuthUser?>> getCurrentUser();
}
