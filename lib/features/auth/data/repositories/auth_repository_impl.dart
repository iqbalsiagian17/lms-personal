import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../shared/models/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorage _secureStorage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorage secureStorage,
  })  : _remoteDataSource = remoteDataSource,
        _secureStorage = secureStorage;

  @override
  Future<Result<AuthUser>> login({
    required String username,
    required String password,
  }) async {
    try {
      final result = await _remoteDataSource.login(
        username: username,
        password: password,
      );
      if (result.token.isNotEmpty) {
        await _secureStorage.saveToken(result.token);
      }
      return Success(result.user);
    } on AppException catch (e) {
      if (e.statusCode == 401) {
        return ErrorResult(UnauthorizedFailure(e.message));
      }
      return ErrorResult(ServerFailure(e.message));
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _remoteDataSource.logout();
    } catch (_) {
      // Tetap hapus token lokal walaupun request logout gagal.
    }
    await _secureStorage.deleteToken();
    return const Success(null);
  }

  @override
  Future<Result<AuthUser?>> getCurrentUser() async {
    final token = await _secureStorage.getToken();
    if (token == null || token.isEmpty) {
      return const Success(null);
    }

    try {
      final user = await _remoteDataSource.me();
      return Success(user);
    } on AppException catch (e) {
      if (e.statusCode == 401) {
        await _secureStorage.deleteToken();
        return const Success(null);
      }
      return ErrorResult(ServerFailure(e.message));
    } catch (_) {
      return const ErrorResult(UnknownFailure());
    }
  }
}
