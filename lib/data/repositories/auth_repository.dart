import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_response.dart';
import '../../../core/network/api_client.dart';

final authRepositoryProvider = Provider((ref) {
  return AuthRepository(ref.watch(apiClientProvider));
});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<AuthResponse> login(String email, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });
    return AuthResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<void> setupPassword(String token, String password) async {
    await _dio.post('/auth/setup-password', data: {
      'token': token.trim(),
      'password': password,
    });
  }

  Future<void> acceptInvite({
    required String token,
    required String name,
    required String password,
  }) async {
    await _dio.post('/auth/invite/accept', data: {
      'token': token.trim(),
      'name': name.trim(),
      'password': password,
    });
  }

  Future<MeResponse> getMe() async {
    final response = await _dio.get('/auth/me');
    return MeResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Map<String, bool>> getPermissions() async {
    final response = await _dio.get('/auth/permissions');
    final data = response.data;
    if (data is Map) {
      return parseBoolMap(data['permissions']);
    }
    return const <String, bool>{};
  }
}
