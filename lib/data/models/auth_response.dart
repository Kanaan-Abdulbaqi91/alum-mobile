import 'user.dart';

Map<String, bool> parseBoolMap(dynamic raw) {
  if (raw is! Map) return const <String, bool>{};
  final result = <String, bool>{};
  raw.forEach((key, value) {
    result[key.toString()] = value == true;
  });
  return Map.unmodifiable(result);
}

class AuthResponse {
  final String token;
  final User user;
  final Map<String, bool> permissions;
  final Map<String, bool>? features;

  const AuthResponse({
    required this.token,
    required this.user,
    this.permissions = const <String, bool>{},
    this.features,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final token = json['token']?.toString() ?? '';
    final userJson = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : <String, dynamic>{};
    final permissions = parseBoolMap(json['permissions']);
    final rawFeatures = json['features'] ?? userJson['features'];
    final features = rawFeatures is Map ? parseBoolMap(rawFeatures) : null;

    return AuthResponse(
      token: token,
      user: User.fromJson(userJson),
      permissions: permissions,
      features: features,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': user.toJson(),
        'permissions': permissions,
        if (features != null) 'features': features,
      };
}

class MeResponse {
  final User user;
  final Map<String, bool> permissions;
  final Map<String, bool>? features;

  const MeResponse({
    required this.user,
    this.permissions = const <String, bool>{},
    this.features,
  });

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : <String, dynamic>{};
    final permissions = parseBoolMap(json['permissions']);
    final rawFeatures = json['features'] ?? userJson['features'];
    final features = rawFeatures is Map ? parseBoolMap(rawFeatures) : null;

    return MeResponse(
      user: User.fromJson(userJson),
      permissions: permissions,
      features: features,
    );
  }
}
