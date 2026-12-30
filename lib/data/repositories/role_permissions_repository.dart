import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../models/role_permission_matrix.dart';
import '../models/user.dart';

final rolePermissionsRepositoryProvider = Provider<RolePermissionsRepository>((ref) {
  return RolePermissionsRepository(ref.watch(apiClientProvider));
});

/// Live RBAC Role Permissions repository matching `backend/src/routes/role-permissions.ts`.
class RolePermissionsRepository {
  final Dio _dio;

  RolePermissionsRepository(this._dio);

  Future<RoleMatrixResponse> getMatrix() async {
    try {
      final response = await _dio.get('/role-permissions');
      return RoleMatrixResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> updateRolePermissions(
    UserRole role,
    Map<String, bool> permissions,
  ) async {
    try {
      await _dio.put('/role-permissions', data: {
        'role': role.apiValue,
        'permissions': permissions,
      });
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }
}
