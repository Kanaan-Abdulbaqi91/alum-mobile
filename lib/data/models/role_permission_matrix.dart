import 'user.dart';

class PermissionCell {
  final bool granted;
  final bool ceiling;

  const PermissionCell({
    required this.granted,
    required this.ceiling,
  });

  PermissionCell copyWith({bool? granted, bool? ceiling}) {
    return PermissionCell(
      granted: granted ?? this.granted,
      ceiling: ceiling ?? this.ceiling,
    );
  }
}

class RoleMatrixResponse {
  final Map<UserRole, Map<String, PermissionCell>> matrix;
  final Map<String, List<String>> features;

  const RoleMatrixResponse({
    required this.matrix,
    required this.features,
  });

  factory RoleMatrixResponse.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    final features = <String, List<String>>{};
    if (rawFeatures is Map) {
      rawFeatures.forEach((k, v) {
        final key = k.toString();
        if (key == 'calculator') return;
        if (v is List) {
          features[key] = v.map((e) => e.toString()).toList();
        }
      });
    }

    final rawMatrix = json['matrix'];
    final matrix = <UserRole, Map<String, PermissionCell>>{};
    if (rawMatrix is Map) {
      rawMatrix.forEach((roleKey, rolePerms) {
        final role = UserRoleX.fromApi(roleKey);
        final cells = <String, PermissionCell>{};
        if (rolePerms is Map) {
          rolePerms.forEach((permKey, cellVal) {
            final pKey = permKey.toString();
            if (pKey.startsWith('calculator:')) return;
            if (cellVal is Map) {
              cells[pKey] = PermissionCell(
                granted: cellVal['granted'] == true,
                ceiling: cellVal['ceiling'] != false,
              );
            } else if (cellVal is bool) {
              cells[pKey] = PermissionCell(granted: cellVal, ceiling: true);
            }
          });
        }
        matrix[role] = cells;
      });
    }

    // Ensure immutable super_admin row exists
    if (!matrix.containsKey(UserRole.superAdmin)) {
      final saCells = <String, PermissionCell>{};
      features.forEach((feat, actions) {
        for (final act in actions) {
          saCells['$feat:$act'] = const PermissionCell(granted: true, ceiling: true);
        }
      });
      matrix[UserRole.superAdmin] = saCells;
    }

    return RoleMatrixResponse(matrix: matrix, features: features);
  }
}

class PolicyAuditEvent {
  final String id;
  final DateTime timestamp;
  final String title;
  final String actorEmail;
  final UserRole? role;

  const PolicyAuditEvent({
    required this.id,
    required this.timestamp,
    required this.title,
    required this.actorEmail,
    this.role,
  });
}
