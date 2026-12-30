import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../data/models/user.dart';
import '../../data/models/auth_response.dart';
import '../../data/repositories/auth_repository.dart';
import '../localization/locale_provider.dart';
import '../network/api_client.dart';
import '../network/api_error.dart';

enum AuthStatus {
  initializing,
  authenticated,
  unauthenticated,
  hydrationError,
}

const Map<String, bool> kDefaultTenantFeatureFlags = {
  'import_export': true,
  'low_stock_alerts': true,
  'analytics': true,
  'user_management': true,
};

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});

class AuthState {
  final AuthStatus status;
  final bool isSubmitting;
  final User? user;
  final String? token;
  final String? error;
  final String? infoBanner;
  final Map<String, bool> permissions;
  final bool permissionsLoaded;
  final Map<String, bool> featureFlags;
  final DateTime? lastPermissionsSyncAt;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.isSubmitting = false,
    this.user,
    this.token,
    this.error,
    this.infoBanner,
    this.permissions = const <String, bool>{},
    this.permissionsLoaded = false,
    this.featureFlags = kDefaultTenantFeatureFlags,
    this.lastPermissionsSyncAt,
  });

  bool get isLoading => status == AuthStatus.initializing || isSubmitting;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && token != null && token!.isNotEmpty && user != null;

  AuthState copyWith({
    AuthStatus? status,
    bool? isSubmitting,
    User? user,
    String? token,
    String? error,
    bool clearError = false,
    String? infoBanner,
    bool clearInfoBanner = false,
    Map<String, bool>? permissions,
    bool? permissionsLoaded,
    Map<String, bool>? featureFlags,
    DateTime? lastPermissionsSyncAt,
  }) {
    return AuthState(
      status: status ?? this.status,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      user: user ?? this.user,
      token: token ?? this.token,
      error: clearError ? null : (error ?? this.error),
      infoBanner: clearInfoBanner ? null : (infoBanner ?? this.infoBanner),
      permissions: permissions ?? this.permissions,
      permissionsLoaded: permissionsLoaded ?? this.permissionsLoaded,
      featureFlags: featureFlags ?? this.featureFlags,
      lastPermissionsSyncAt: lastPermissionsSyncAt ?? this.lastPermissionsSyncAt,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);
  FlutterSecureStorage get _storage => ref.read(secureStorageProvider);

  @override
  AuthState build() {
    ref.read(sessionExpirationHandlerProvider).register((code) {
      handleUnauthorized(code: code);
    });
    Future.microtask(_init);
    return const AuthState(status: AuthStatus.initializing);
  }

  Future<void> _init() async {
    try {
      String? token;
      try {
        token = await _storage.read(key: 'auth_token');
      } catch (_) {
        token = null;
      }

      if (token == null || token.isEmpty) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      try {
        final me = await _repository.getMe();
        await ref.read(localeProvider.notifier).applyFromServer(me.user.preferredLanguage);

        state = AuthState(
          status: AuthStatus.authenticated,
          token: token,
          user: me.user,
          permissions: me.permissions,
          permissionsLoaded: true,
          featureFlags: me.features ?? kDefaultTenantFeatureFlags,
          lastPermissionsSyncAt: DateTime.now(),
        );
      } catch (e) {
        final apiErr = AppApiException.fromError(e);
        if (apiErr.isUnauthorized || apiErr.isForbidden) {
          await _clearTokenQuietly();
          state = AuthState(
            status: AuthStatus.unauthenticated,
            infoBanner: apiErr.code == 'TENANT_SUSPENDED'
                ? 'Your organization workspace has been suspended. Contact your administrator.'
                : 'Your session expired. Please sign in again.',
          );
        } else {
          // Transient offline/network error on boot: keep token and let user retry
          state = AuthState(
            status: AuthStatus.hydrationError,
            token: token,
            error: apiErr.message,
          );
        }
      }
    } catch (_) {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> retryHydration() async {
    state = state.copyWith(status: AuthStatus.initializing, clearError: true);
    await _init();
  }

  Future<void> handleUnauthorized({String? code}) async {
    await _clearTokenQuietly();
    final banner = code == 'TENANT_SUSPENDED'
        ? 'Your organization workspace has been suspended. Contact your administrator.'
        : 'Your session has expired. Please sign in again.';
    state = AuthState(
      status: AuthStatus.unauthenticated,
      infoBanner: banner,
    );
  }

  Future<void> _clearTokenQuietly() async {
    try {
      await _storage.delete(key: 'auth_token');
    } catch (_) {}
  }

  Future<String?> getRememberedEmail() async {
    try {
      final remember = await _storage.read(key: 'remember_device');
      if (remember == 'true') {
        final timestampStr = await _storage.read(key: 'remember_timestamp');
        if (timestampStr != null) {
          final timestamp = DateTime.tryParse(timestampStr);
          if (timestamp != null && DateTime.now().difference(timestamp).inDays <= 7) {
            return await _storage.read(key: 'remembered_email');
          }
        } else {
          return await _storage.read(key: 'remembered_email');
        }
      }
    } catch (_) {
      // Storage unavailable
    }
    return null;
  }

  void clearError() {
    if (state.error != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void clearInfoBanner() {
    if (state.infoBanner != null) {
      state = state.copyWith(clearInfoBanner: true);
    }
  }

  Future<bool> login(String email, String password, {bool rememberDevice = true}) async {
    state = state.copyWith(isSubmitting: true, clearError: true, clearInfoBanner: true);
    try {
      final AuthResponse authResponse = await _repository.login(email, password);
      final token = authResponse.token;
      final user = authResponse.user;

      if (token.isEmpty) {
        state = state.copyWith(
          isSubmitting: false,
          status: AuthStatus.unauthenticated,
          error: 'Authentication failed: server returned an empty session token.',
        );
        return false;
      }

      try {
        await _storage.write(key: 'auth_token', value: token);
        if (rememberDevice) {
          await _storage.write(key: 'remember_device', value: 'true');
          await _storage.write(key: 'remembered_email', value: email.trim());
          await _storage.write(key: 'remember_timestamp', value: DateTime.now().toIso8601String());
        } else {
          await _storage.delete(key: 'remember_device');
          await _storage.delete(key: 'remembered_email');
          await _storage.delete(key: 'remember_timestamp');
        }
      } catch (_) {}

      await ref.read(localeProvider.notifier).applyFromServer(user.preferredLanguage);

      state = AuthState(
        status: AuthStatus.authenticated,
        isSubmitting: false,
        token: token,
        user: user,
        permissions: authResponse.permissions,
        permissionsLoaded: true,
        featureFlags: authResponse.features ?? kDefaultTenantFeatureFlags,
        lastPermissionsSyncAt: DateTime.now(),
      );
      return true;
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      String errorMessage = apiErr.message;
      if (e is DioException && e.response?.statusCode == 401) {
        errorMessage = apiErr.code == 'TENANT_SUSPENDED'
            ? 'Your organization workspace is suspended. Contact your administrator.'
            : 'Invalid corporate credentials. Please check your email and password.';
      }
      state = state.copyWith(
        isSubmitting: false,
        status: AuthStatus.unauthenticated,
        error: errorMessage,
      );
      return false;
    }
  }

  /// Biometric unlock verifies an existing persisted JWT against GET /auth/me.
  /// Never uses hardcoded passwords or offline mock tokens.
  Future<bool> loginWithBiometrics() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      if (token == null || token.isEmpty) {
        return false;
      }
      await _init();
      return state.isAuthenticated;
    } catch (_) {
      return false;
    }
  }

  /// Refreshes effective 3-layer permissions from GET /api/auth/permissions.
  Future<bool> refreshPermissions({bool force = false}) async {
    if (!state.isAuthenticated) return false;
    if (!force && state.lastPermissionsSyncAt != null) {
      if (DateTime.now().difference(state.lastPermissionsSyncAt!).inSeconds < 60) {
        return true;
      }
    }
    try {
      final perms = await _repository.getPermissions();
      state = state.copyWith(
        permissions: perms,
        permissionsLoaded: true,
        lastPermissionsSyncAt: DateTime.now(),
      );
      return true;
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (apiErr.isUnauthorized) {
        await handleUnauthorized(code: apiErr.code);
      }
      return false;
    }
  }

  /// Safely merges partial user payloads (e.g. from PUT /api/profile) without
  /// wiping tenantId, tenantSlug, or role metadata.
  void updateUser(User updatedUser) {
    final current = state.user;
    if (current == null) {
      state = state.copyWith(user: updatedUser);
      return;
    }
    final merged = current.copyWith(
      name: updatedUser.name.isNotEmpty ? updatedUser.name : current.name,
      email: updatedUser.email.isNotEmpty ? updatedUser.email : current.email,
      preferredLanguage: updatedUser.preferredLanguage.isNotEmpty
          ? updatedUser.preferredLanguage
          : current.preferredLanguage,
      tenantId: updatedUser.tenantId ?? current.tenantId,
      tenantSlug: updatedUser.tenantSlug ?? current.tenantSlug,
      phone: updatedUser.phone ?? current.phone,
      avatarUrl: updatedUser.avatarUrl ?? current.avatarUrl,
    );
    state = state.copyWith(user: merged);
  }

  Future<void> logout() async {
    await _clearTokenQuietly();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
