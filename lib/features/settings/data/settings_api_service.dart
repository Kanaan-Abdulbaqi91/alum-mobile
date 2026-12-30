import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../data/models/user.dart';

class TenantInfo {
  final String id;
  final String name;
  final String slug;
  final bool isActive;

  const TenantInfo({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
  });

  factory TenantInfo.fromJson(Map<String, dynamic> json) {
    return TenantInfo(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      isActive: json['isActive'] == true || json['is_active'] == true,
    );
  }
}

final settingsApiServiceProvider = Provider<SettingsApiService>((ref) {
  final dio = ref.watch(apiClientProvider);
  return SettingsApiService(dio);
});

class SettingsApiService {
  final Dio _dio;

  SettingsApiService(this._dio);

  Future<TenantInfo> getTenant() async {
    final response = await _dio.get('/tenant');
    final data = response.data;
    if (data is Map<String, dynamic> && data['tenant'] is Map<String, dynamic>) {
      return TenantInfo.fromJson(data['tenant'] as Map<String, dynamic>);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Invalid tenant response format',
    );
  }

  Future<TenantInfo> updateTenantName(String name) async {
    final response = await _dio.put(
      '/tenant',
      data: {'name': name.trim()},
    );
    final data = response.data;
    if (data is Map<String, dynamic> && data['tenant'] is Map<String, dynamic>) {
      return TenantInfo.fromJson(data['tenant'] as Map<String, dynamic>);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Invalid update tenant response format',
    );
  }

  Future<User> updateProfile({String? name, String? preferredLanguage}) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name.trim();
    if (preferredLanguage != null) payload['preferredLanguage'] = preferredLanguage;

    final response = await _dio.put('/profile', data: payload);
    final data = response.data;
    if (data is Map<String, dynamic> && data['user'] is Map<String, dynamic>) {
      return User.fromJson(data['user'] as Map<String, dynamic>);
    }
    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Invalid update profile response format',
    );
  }

  Future<void> updatePassword(String currentPassword, String newPassword) async {
    await _dio.put(
      '/profile/password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}
