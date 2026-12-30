import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../models/tenant_models.dart';
import '../models/user.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) {
  return TenantRepository(ref.watch(apiClientProvider));
});

/// Super Admin multi-tenant orchestration repository matching `backend/src/routes/super-admin.ts`.
class TenantRepository {
  final Dio _dio;

  TenantRepository(this._dio);

  Future<List<TenantSummary>> getTenants() async {
    try {
      final res = await _dio.get('/super-admin/tenants');
      final list = (res.data['tenants'] as List?) ?? const [];
      return list
          .whereType<Map>()
          .map((e) => TenantSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantSummary> createTenant({
    required String tenantName,
    required String tenantSlug,
    required String adminName,
    required String adminEmail,
  }) async {
    try {
      final res = await _dio.post('/super-admin/tenants', data: {
        'tenantName': tenantName.trim(),
        'tenantSlug': tenantSlug.trim().toLowerCase(),
        'adminName': adminName.trim(),
        'adminEmail': adminEmail.trim(),
      });
      final raw = (res.data is Map && res.data['tenant'] is Map) ? res.data['tenant'] : res.data;
      return TenantSummary.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantDetail> getTenantDetail(String tenantId) async {
    try {
      final res = await _dio.get('/super-admin/tenants/$tenantId');
      final raw = (res.data is Map && res.data['tenant'] is Map) ? res.data['tenant'] : res.data;
      return TenantDetail.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantSummary> updateTenantName(String tenantId, String name) async {
    try {
      final res = await _dio.put('/super-admin/tenants/$tenantId', data: {'name': name.trim()});
      final raw = (res.data is Map && res.data['tenant'] is Map) ? res.data['tenant'] : res.data;
      return TenantSummary.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantSummary> toggleTenantActive(String tenantId, bool isActive) async {
    try {
      final res = await _dio.patch('/super-admin/tenants/$tenantId', data: {'isActive': isActive});
      final raw = (res.data is Map && res.data['tenant'] is Map) ? res.data['tenant'] : res.data;
      return TenantSummary.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<User>> getTenantUsers(String tenantId) async {
    try {
      final res = await _dio.get('/super-admin/tenants/$tenantId/users');
      final list = (res.data['users'] as List?) ?? const [];
      return list
          .whereType<Map>()
          .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<User> updateTenantUser(
    String tenantId,
    String userId, {
    UserRole? role,
    bool? isActive,
  }) async {
    try {
      final res = await _dio.put('/super-admin/tenants/$tenantId/users/$userId', data: {
        if (role != null) 'role': role.apiValue,
        'isActive': ?isActive,
      });
      final raw = (res.data is Map && res.data['user'] is Map) ? res.data['user'] : res.data;
      return User.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<TenantInvitation>> getTenantInvitations(String tenantId) async {
    try {
      final res = await _dio.get('/super-admin/tenants/$tenantId/invitations');
      final list = (res.data['invitations'] as List?) ?? const [];
      return list
          .whereType<Map>()
          .map((e) => TenantInvitation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantInvitation> inviteTenantUser(
    String tenantId, {
    required String email,
    required UserRole role,
  }) async {
    try {
      final res = await _dio.post('/super-admin/tenants/$tenantId/invitations', data: {
        'email': email.trim(),
        'role': role.apiValue,
      });
      final raw = (res.data is Map && res.data['invitation'] is Map)
          ? res.data['invitation']
          : res.data;
      return TenantInvitation.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> resendInvitation(String tenantId, String invitationId) async {
    try {
      await _dio.post('/super-admin/tenants/$tenantId/invitations/$invitationId/resend');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> revokeInvitation(String tenantId, String invitationId) async {
    try {
      await _dio.delete('/super-admin/tenants/$tenantId/invitations/$invitationId');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<TenantFeatureFlag>> getTenantFeatures(String tenantId) async {
    try {
      final res = await _dio.get('/super-admin/tenants/$tenantId/features');
      final list = (res.data['features'] as List?) ?? const [];
      return list
          .whereType<Map>()
          .map((e) => TenantFeatureFlag.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<TenantFeatureFlag> setTenantFeature(
    String tenantId,
    String featureKey,
    bool isEnabled,
  ) async {
    try {
      final res = await _dio.put(
        '/super-admin/tenants/$tenantId/features/$featureKey',
        data: {'isEnabled': isEnabled},
      );
      final raw = (res.data is Map && res.data['feature'] is Map) ? res.data['feature'] : res.data;
      return TenantFeatureFlag.fromJson(Map<String, dynamic>.from(raw as Map));
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }
}
