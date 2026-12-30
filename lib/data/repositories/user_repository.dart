import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/user_permissions_dto.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final userRepositoryProvider = Provider((ref) {
  return UserRepository(ref.watch(apiClientProvider));
});

/// Live tenant user directory repository matching `backend/src/routes/users.ts`.
class UserRepository {
  final Dio _dio;

  UserRepository(this._dio);

  Future<List<User>> getUsers({int page = 1, int limit = 100}) async {
    try {
      final response = await _dio.get('/users', queryParameters: {
        'page': page,
        'limit': limit,
      });
      final users = (response.data['users'] as List?) ?? const [];
      return users
          .whereType<Map>()
          .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<User>> searchUsers(String query) async {
    try {
      final response = await _dio.get('/users/search', queryParameters: {'q': query.trim()});
      final users = (response.data['users'] as List?) ?? const [];
      return users
          .whereType<Map>()
          .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<User> getUser(String id) async {
    try {
      final response = await _dio.get('/users/$id');
      final data = response.data;
      final raw = (data is Map && data['user'] is Map) ? data['user'] : data;
      return User.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<User> inviteUser({
    required String email,
    required UserRole role,
    String? name,
  }) async {
    try {
      final response = await _dio.post('/users/invite', data: {
        'email': email.trim(),
        'role': role.apiValue,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      });
      final data = response.data;
      final raw = (data is Map && data['user'] is Map) ? data['user'] : data;
      return User.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Updates role and/or active status via `PUT /api/users`.
  Future<User> updateUserRoleAndStatus({
    required String userId,
    UserRole? role,
    bool? isActive,
  }) async {
    try {
      final response = await _dio.put('/users', data: {
        'userId': userId,
        if (role != null) 'role': role.apiValue,
        'isActive': ?isActive,
      });
      final data = response.data;
      final raw = (data is Map && data['user'] is Map) ? data['user'] : data;
      return User.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<User> patchUser(
    String id, {
    String? name,
    UserRole? role,
    bool? isActive,
    String? preferredLanguage,
  }) async {
    try {
      final response = await _dio.patch('/users/$id', data: {
        if (name != null) 'name': name.trim(),
        if (role != null) 'role': role.apiValue,
        'isActive': ?isActive,
        'preferredLanguage': ?preferredLanguage,
      });
      final data = response.data;
      final raw = (data is Map && data['user'] is Map) ? data['user'] : data;
      return User.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _dio.delete('/users/$id');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<UserPermissionsResponse> getUserPermissions(String id) async {
    try {
      final response = await _dio.get('/users/$id/permissions');
      return UserPermissionsResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<Map<String, bool>> updateUserPermissions(
    String id,
    Map<String, bool> permissions,
  ) async {
    try {
      final response = await _dio.patch('/users/$id/permissions', data: {
        'permissions': permissions,
      });
      final raw = (response.data is Map ? response.data['permissions'] : null) as Map?;
      if (raw == null) return permissions;
      return raw.map((k, v) => MapEntry(k.toString(), v == true));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }
}
