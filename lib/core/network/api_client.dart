import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_config.dart';

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());

/// Lightweight decoupled hook so Dio's 401 interceptor can trigger session
/// expiration without creating a circular Riverpod dependency on authProvider.
class SessionExpirationHandler {
  void Function(String? code)? _onUnauthorized;
  bool _handling = false;

  void register(void Function(String? code) callback) {
    _onUnauthorized = callback;
  }

  void notifyUnauthorized(String? code) {
    if (_handling) return;
    _handling = true;
    try {
      _onUnauthorized?.call(code);
    } finally {
      Future.delayed(const Duration(milliseconds: 500), () {
        _handling = false;
      });
    }
  }
}

final sessionExpirationHandlerProvider = Provider<SessionExpirationHandler>((ref) {
  return SessionExpirationHandler();
});

const _publicAuthPaths = <String>[
  '/auth/login',
  '/auth/register',
  '/auth/setup-password',
  '/auth/invite/accept',
];

bool _isPublicAuthPath(String path) {
  return _publicAuthPaths.any((p) => path.contains(p));
}

final apiClientProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  final sessionHandler = ref.watch(sessionExpirationHandlerProvider);

  final dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
    },
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      if (!_isPublicAuthPath(options.path)) {
        try {
          final token = await secureStorage.read(key: 'auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        } catch (_) {
          // Safe fallback in headless unit tests where secure storage plugin isn't registered
        }
      }
      return handler.next(options);
    },
    onError: (DioException e, handler) async {
      if (e.response?.statusCode == 401 && !_isPublicAuthPath(e.requestOptions.path)) {
        String? code;
        final data = e.response?.data;
        if (data is Map && data['code'] != null) {
          code = data['code'].toString();
        }
        try {
          await secureStorage.delete(key: 'auth_token');
        } catch (_) {}
        sessionHandler.notifyUnauthorized(code);
      }
      return handler.next(e);
    },
  ));

  return dio;
});
