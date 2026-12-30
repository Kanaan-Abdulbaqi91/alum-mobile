import 'package:albar_mobile/data/models/role_permission_matrix.dart';
import 'package:albar_mobile/data/models/tenant_models.dart';
import 'package:albar_mobile/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RoleMatrixResponse', () {
    test('parses features/matrix, strips calculator, and injects super_admin', () {
      final res = RoleMatrixResponse.fromJson({
        'features': {
          'inventory': ['read', 'create'],
          'calculator': ['read', 'create'],
        },
        'matrix': {
          'manager': {
            'inventory:read': {'granted': true, 'ceiling': true},
            'inventory:create': {'granted': false, 'ceiling': true},
            'calculator:read': {'granted': true, 'ceiling': true},
          },
        },
      });

      expect(res.features.containsKey('inventory'), isTrue);
      expect(res.features.containsKey('calculator'), isFalse);
      expect(res.matrix[UserRole.manager]?['inventory:read']?.granted, isTrue);
      expect(res.matrix[UserRole.manager]?['inventory:create']?.granted, isFalse);
      expect(res.matrix[UserRole.manager]?.containsKey('calculator:read'), isFalse);
      expect(res.matrix[UserRole.superAdmin]?['inventory:create']?.granted, isTrue);
    });
  });

  group('Tenant models', () {
    test('computes TenantInvitation status (accepted / expired / pending)', () {
      final accepted = TenantInvitation(
        id: '1',
        tenantId: 't1',
        email: 'a@b.com',
        role: UserRole.admin,
        accepted: true,
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      final expired = TenantInvitation(
        id: '2',
        tenantId: 't1',
        email: 'b@b.com',
        role: UserRole.manager,
        accepted: false,
        expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
      );
      final pending = TenantInvitation(
        id: '3',
        tenantId: 't1',
        email: 'c@b.com',
        role: UserRole.operation,
        accepted: false,
        expiresAt: DateTime.now().add(const Duration(days: 5)),
      );

      expect(accepted.status, InvitationStatus.accepted);
      expect(expired.status, InvitationStatus.expired);
      expect(pending.status, InvitationStatus.pending);
    });

    test('maps all 4 tenant feature flag keys to human labels', () {
      expect(TenantFeatureKey.fromApi('import_export'), TenantFeatureKey.importExport);
      expect(TenantFeatureKey.fromApi('low_stock_alerts'), TenantFeatureKey.lowStockAlerts);
      expect(TenantFeatureKey.fromApi('analytics'), TenantFeatureKey.analytics);
      expect(TenantFeatureKey.fromApi('user_management'), TenantFeatureKey.userManagement);
    });
  });
}
