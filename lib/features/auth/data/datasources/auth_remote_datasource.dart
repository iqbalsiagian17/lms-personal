import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../shared/models/user_role.dart';
import '../../domain/entities/auth_user.dart';

class AuthRemoteDataSource {
  final Dio _dio;

  const AuthRemoteDataSource(this._dio);

  Future<({String token, AuthUser user})> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {
          'username': username,
          'password': password,
        },
      );

      final body = response.data ?? {};
      if (body['success'] == false) {
        throw AppException(
          body['message'] as String? ?? 'Invalid username or password.',
          statusCode: response.statusCode,
        );
      }

      final data = body['data'] as Map<String, dynamic>? ?? {};
      final token = data['token'] as String? ?? '';

      try {
        final user = _parseUser(data);
        return (token: token, user: user);
      } on AppException {
        // Revoke token immediately if role is not allowed on mobile.
        if (token.isNotEmpty) {
          await _revokeToken(token);
        }
        rethrow;
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;
      String message = 'Connection error with LMS API server. Please ensure lms-api is running.';
      if (responseData is Map<String, dynamic>) {
        message = responseData['message'] as String? ?? message;
        // Handle Laravel validation errors (422)
        final errors = responseData['errors'];
        if (errors is Map<String, dynamic> && errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            message = firstError.first.toString();
          }
        }
      }
      throw AppException(message, statusCode: e.response?.statusCode);
    }
  }

  Future<AuthUser> me() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
      final body = response.data ?? {};
      final data = body['data'] as Map<String, dynamic>? ?? {};
      return _parseUser(data);
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final message = responseData is Map<String, dynamic>
          ? (responseData['message'] as String? ?? 'Session expired.')
          : 'Failed to retrieve user profile.';
      throw AppException(message, statusCode: e.response?.statusCode);
    }
  }

  Future<void> logout() async {
    await _dio.post<void>(ApiEndpoints.logout);
  }

  Future<void> _revokeToken(String token) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.logout,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {
      // Non-blocking cleanup.
    }
  }

  AuthUser _parseUser(Map<String, dynamic> data) {
    final userType = (data['user_type'] as String? ?? '').toLowerCase();

    if (userType == 'student') {
      if (data['is_blocked'] == true) {
        final title = data['block_title'] as String? ?? 'Account Blocked';
        final msg = data['block_message'] as String? ??
            'Your student account is currently restricted. Please contact Academic Affairs.';
        throw AppException('$title: $msg', statusCode: 403);
      }
      return AuthUser(
        id: data['npm']?.toString() ?? '',
        name: data['name'] as String? ?? 'Student',
        email: data['email'] as String? ?? '',
        photo: data['photo'] as String?,
        program: data['program'] as String?,
        role: UserRole.student,
      );
    }

    if (userType == 'employee') {
      final availableRoles = data['available_roles'];
      final hasLecturerRole = availableRoles is List &&
          availableRoles.any(
            (r) =>
                r is Map<String, dynamic> &&
                (r['role_key'] as String? ?? '').toLowerCase() == 'lecturer',
          );

      final lecturerPrograms = data['lecturer_programs'];
      final hasLecturerPrograms =
          lecturerPrograms is List && lecturerPrograms.isNotEmpty;

      if (!hasLecturerRole && !hasLecturerPrograms) {
        throw const AppException(
          'Access denied. Only Student and Lecturer accounts can sign in to the mobile app.',
          statusCode: 403,
        );
      }

      return AuthUser(
        id: data['nip']?.toString() ?? '',
        name: data['name'] as String? ?? 'Lecturer',
        email: data['email'] as String? ?? '',
        photo: data['photo'] as String?,
        program: hasLecturerPrograms ? lecturerPrograms.first.toString() : null,
        role: UserRole.lecturer,
      );
    }

    throw const AppException(
      'Access denied. Only Student and Lecturer accounts can sign in to the mobile app.',
      statusCode: 403,
    );
  }
}
