import 'user.dart';

enum TenantFeatureKey {
  importExport('import_export', 'Import / Export (CSV & JSON)'),
  lowStockAlerts('low_stock_alerts', 'Low-Stock Alerts'),
  analytics('analytics', 'Executive Analytics & Dashboard'),
  userManagement('user_management', 'User Directory & Invites');

  final String apiKey;
  final String label;

  const TenantFeatureKey(this.apiKey, this.label);

  static TenantFeatureKey? fromApi(String key) {
    for (final k in values) {
      if (k.apiKey == key) return k;
    }
    return null;
  }
}

class TenantSummary {
  final String id;
  final String name;
  final String slug;
  final bool isActive;
  final DateTime? createdAt;
  final int userCount;

  const TenantSummary({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    this.createdAt,
    this.userCount = 0,
  });

  factory TenantSummary.fromJson(Map<String, dynamic> json) {
    return TenantSummary(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      isActive: json['isActive'] == true || json['is_active'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'] ?? '').toString()),
      userCount: (json['userCount'] ?? json['user_count'] ?? 0) is num
          ? ((json['userCount'] ?? json['user_count']) as num).toInt()
          : int.tryParse('${json['userCount'] ?? json['user_count'] ?? 0}') ?? 0,
    );
  }
}

class TenantDetail {
  final String id;
  final String name;
  final String slug;
  final bool isActive;
  final DateTime? createdAt;
  final int totalUserCount;
  final int activeUserCount;
  final int pendingInvitationCount;

  const TenantDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    this.createdAt,
    this.totalUserCount = 0,
    this.activeUserCount = 0,
    this.pendingInvitationCount = 0,
  });

  factory TenantDetail.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) => v is num ? v.toInt() : (int.tryParse('${v ?? 0}') ?? 0);
    return TenantDetail(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      isActive: json['isActive'] == true || json['is_active'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'] ?? '').toString()),
      totalUserCount: parseInt(json['totalUserCount'] ?? json['userCount'] ?? json['user_count']),
      activeUserCount: parseInt(json['activeUserCount'] ?? json['active_user_count']),
      pendingInvitationCount:
          parseInt(json['pendingInvitationCount'] ?? json['pending_invitation_count']),
    );
  }
}

enum InvitationStatus { pending, accepted, expired }

class TenantInvitation {
  final String id;
  final String tenantId;
  final String email;
  final UserRole role;
  final bool accepted;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  const TenantInvitation({
    required this.id,
    required this.tenantId,
    required this.email,
    required this.role,
    required this.accepted,
    this.expiresAt,
    this.createdAt,
  });

  InvitationStatus get status {
    if (accepted) return InvitationStatus.accepted;
    if (expiresAt != null && expiresAt!.isBefore(DateTime.now())) {
      return InvitationStatus.expired;
    }
    return InvitationStatus.pending;
  }

  factory TenantInvitation.fromJson(Map<String, dynamic> json) {
    return TenantInvitation(
      id: json['id']?.toString() ?? '',
      tenantId: (json['tenantId'] ?? json['tenant_id'] ?? '').toString(),
      email: json['email']?.toString() ?? '',
      role: UserRoleX.fromApi(json['role']),
      accepted: json['accepted'] == true,
      expiresAt: DateTime.tryParse((json['expiresAt'] ?? json['expires_at'] ?? '').toString()),
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'] ?? '').toString()),
    );
  }
}

class TenantFeatureFlag {
  final String id;
  final String featureKey;
  final bool isEnabled;

  const TenantFeatureFlag({
    required this.id,
    required this.featureKey,
    required this.isEnabled,
  });

  String get displayLabel => TenantFeatureKey.fromApi(featureKey)?.label ?? featureKey;

  factory TenantFeatureFlag.fromJson(Map<String, dynamic> json) {
    return TenantFeatureFlag(
      id: json['id']?.toString() ?? '',
      featureKey: (json['featureKey'] ?? json['feature_key'] ?? '').toString(),
      isEnabled: json['isEnabled'] == true || json['is_enabled'] == true,
    );
  }
}
