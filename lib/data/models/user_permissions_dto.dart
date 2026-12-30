import 'user.dart';

class UserPermissionsResponse {
  final String userId;
  final UserRole role;
  final Map<String, bool> permissions;
  final Set<String> ceiling;

  const UserPermissionsResponse({
    required this.userId,
    required this.role,
    required this.permissions,
    required this.ceiling,
  });

  factory UserPermissionsResponse.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'];
    final perms = <String, bool>{};
    if (rawPerms is Map) {
      rawPerms.forEach((k, v) => perms[k.toString()] = v == true);
    }

    final rawCeiling = json['ceiling'];
    final ceiling = <String>{};
    if (rawCeiling is List) {
      for (final item in rawCeiling) {
        ceiling.add(item.toString());
      }
    }

    return UserPermissionsResponse(
      userId: (json['userId'] ?? json['user_id'] ?? '').toString(),
      role: UserRoleX.fromApi(json['role']),
      permissions: perms,
      ceiling: ceiling,
    );
  }
}
