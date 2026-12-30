enum UserRole { admin, superAdmin, manager, operation, preparer, reviewer }

extension UserRoleX on UserRole {
  /// Exact snake_case string expected by the alum-store backend API.
  String get apiValue {
    switch (this) {
      case UserRole.superAdmin:
        return 'super_admin';
      case UserRole.admin:
        return 'admin';
      case UserRole.manager:
        return 'manager';
      case UserRole.reviewer:
        return 'reviewer';
      case UserRole.operation:
        return 'operation';
      case UserRole.preparer:
        return 'preparer';
    }
  }

  String get displayLabel {
    switch (this) {
      case UserRole.superAdmin:
        return 'Super Admin';
      case UserRole.admin:
        return 'Admin';
      case UserRole.manager:
        return 'Manager';
      case UserRole.reviewer:
        return 'Reviewer';
      case UserRole.operation:
        return 'Operation';
      case UserRole.preparer:
        return 'Preparer';
    }
  }

  static UserRole fromApi(dynamic raw, {UserRole fallback = UserRole.operation}) {
    if (raw == null) return fallback;
    final normalized = raw.toString().trim().toLowerCase().replaceAll('_', '');
    switch (normalized) {
      case 'superadmin':
        return UserRole.superAdmin;
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      case 'reviewer':
        return UserRole.reviewer;
      case 'operation':
        return UserRole.operation;
      case 'preparer':
        return UserRole.preparer;
      default:
        return fallback;
    }
  }
}

enum UserRoleCategory {
  supervisor,
  operator,
  qa,
  admin,
}

enum UserStatus {
  active,
  idle,
  suspended,
  pending,
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final bool isActive;
  final String preferredLanguage;

  bool get canManageTenant => role == UserRole.admin || role == UserRole.superAdmin;
  final String? tenantId;
  final String? tenantSlug;
  final String? phone;
  final String? roleTitle;
  final UserRoleCategory roleCategory;
  final String department;
  final String machineryLine;
  final String badgeId;
  final String shift;
  final UserStatus status;
  final String telemetryStatus;
  final String? avatarUrl;
  final bool twoFactorActive;
  final DateTime? lastPingAt;
  final String? machineryIconName;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = UserRole.operation,
    this.isActive = true,
    this.preferredLanguage = 'en',
    this.tenantId,
    this.tenantSlug,
    this.phone,
    this.roleTitle,
    this.roleCategory = UserRoleCategory.operator,
    this.department = 'General Operations',
    this.machineryLine = 'Plant Floor',
    this.badgeId = '',
    this.shift = 'Shift A (06:00 - 14:00)',
    this.status = UserStatus.active,
    this.telemetryStatus = 'Active Telemetry',
    this.avatarUrl,
    this.twoFactorActive = false,
    this.lastPingAt,
    this.machineryIconName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final UserRole parsedRole = UserRoleX.fromApi(json['role']);

    UserRoleCategory parsedRoleCategory = UserRoleCategory.operator;
    final catRaw = json['roleCategory'] ?? json['role_category'] ?? json['category'];
    if (catRaw != null) {
      final catStr = catRaw.toString().toLowerCase();
      for (final c in UserRoleCategory.values) {
        if (c.name.toLowerCase() == catStr) {
          parsedRoleCategory = c;
          break;
        }
      }
    } else {
      if (parsedRole == UserRole.admin || parsedRole == UserRole.superAdmin) {
        parsedRoleCategory = UserRoleCategory.admin;
      } else if (parsedRole == UserRole.manager) {
        parsedRoleCategory = UserRoleCategory.supervisor;
      } else if (parsedRole == UserRole.reviewer) {
        parsedRoleCategory = UserRoleCategory.qa;
      }
    }

    UserStatus parsedStatus = UserStatus.active;
    final statusRaw = json['status'];
    if (statusRaw != null) {
      final statusStr = statusRaw.toString().toLowerCase();
      for (final s in UserStatus.values) {
        if (s.name.toLowerCase() == statusStr) {
          parsedStatus = s;
          break;
        }
      }
    }

    final isActiveRaw = json['isActive'] ?? json['is_active'];
    final bool isActive = isActiveRaw is bool
        ? isActiveRaw
        : (isActiveRaw != null
            ? isActiveRaw.toString() == 'true' || isActiveRaw == 1
            : (parsedStatus == UserStatus.active));

    final rawName = json['name'] ??
        '${json['firstName'] ?? json['first_name'] ?? ''} ${json['lastName'] ?? json['last_name'] ?? ''}'
            .trim();

    return User(
      id: json['id']?.toString() ?? '',
      name: rawName.toString().isNotEmpty ? rawName.toString() : 'User',
      email: (json['email'] ?? '')?.toString() ?? '',
      role: parsedRole,
      isActive: isActive,
      preferredLanguage: (json['preferredLanguage'] ?? json['preferred_language'] ?? 'en')?.toString() ?? 'en',
      tenantId: (json['tenantId'] ?? json['tenant_id'])?.toString(),
      tenantSlug: (json['tenantSlug'] ?? json['tenant_slug'])?.toString(),
      phone: json['phone']?.toString(),
      roleTitle: json['roleTitle']?.toString() ?? json['role_title']?.toString(),
      roleCategory: parsedRoleCategory,
      department: json['department']?.toString() ?? 'General Operations',
      machineryLine: json['machineryLine']?.toString() ?? json['machinery_line']?.toString() ?? 'Plant Floor',
      badgeId: json['badgeId']?.toString() ?? json['badge_id']?.toString() ?? '',
      shift: json['shift']?.toString() ?? 'Shift A (06:00 - 14:00)',
      status: parsedStatus,
      telemetryStatus: json['telemetryStatus']?.toString() ?? json['telemetry_status']?.toString() ?? 'Active Telemetry',
      avatarUrl: json['avatarUrl']?.toString() ?? json['avatar_url']?.toString(),
      twoFactorActive: json['twoFactorActive'] == true || json['two_factor_active'] == true,
      lastPingAt: json['lastPingAt'] != null ? DateTime.tryParse(json['lastPingAt'].toString()) : null,
      machineryIconName: json['machineryIconName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.apiValue,
      'isActive': isActive,
      'preferredLanguage': preferredLanguage,
      if (tenantId != null) 'tenantId': tenantId,
      if (tenantSlug != null) 'tenantSlug': tenantSlug,
      if (phone != null) 'phone': phone,
      if (roleTitle != null) 'roleTitle': roleTitle,
      'roleCategory': roleCategory.name,
      'department': department,
      'machineryLine': machineryLine,
      'badgeId': badgeId,
      'shift': shift,
      'status': status.name,
      'telemetryStatus': telemetryStatus,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'twoFactorActive': twoFactorActive,
      if (lastPingAt != null) 'lastPingAt': lastPingAt!.toIso8601String(),
      if (machineryIconName != null) 'machineryIconName': machineryIconName,
      'initials': initials,
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    bool? isActive,
    String? preferredLanguage,
    String? tenantId,
    String? tenantSlug,
    String? phone,
    String? roleTitle,
    UserRoleCategory? roleCategory,
    String? department,
    String? machineryLine,
    String? badgeId,
    String? shift,
    UserStatus? status,
    String? telemetryStatus,
    String? avatarUrl,
    bool? twoFactorActive,
    DateTime? lastPingAt,
    String? machineryIconName,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      tenantId: tenantId ?? this.tenantId,
      tenantSlug: tenantSlug ?? this.tenantSlug,
      phone: phone ?? this.phone,
      roleTitle: roleTitle ?? this.roleTitle,
      roleCategory: roleCategory ?? this.roleCategory,
      department: department ?? this.department,
      machineryLine: machineryLine ?? this.machineryLine,
      badgeId: badgeId ?? this.badgeId,
      shift: shift ?? this.shift,
      status: status ?? this.status,
      telemetryStatus: telemetryStatus ?? this.telemetryStatus,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      twoFactorActive: twoFactorActive ?? this.twoFactorActive,
      lastPingAt: lastPingAt ?? this.lastPingAt,
      machineryIconName: machineryIconName ?? this.machineryIconName,
    );
  }

  String get displayRole => roleTitle ?? role.displayLabel;

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      final first = parts[0].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      final second = parts[1].replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (first.isNotEmpty && second.isNotEmpty) {
        return '${first[0]}${second[0]}'.toUpperCase();
      }
    }
    final clean = name.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    return clean.isNotEmpty ? clean[0].toUpperCase() : 'U';
  }
}
