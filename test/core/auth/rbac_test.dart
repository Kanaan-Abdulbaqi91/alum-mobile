import 'package:albar_mobile/core/auth/rbac.dart';
import 'package:albar_mobile/core/router/app_routes.dart';
import 'package:albar_mobile/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserRoleX serialization', () {
    test('serializes and parses super_admin in snake_case', () {
      expect(UserRole.superAdmin.apiValue, 'super_admin');
      expect(UserRoleX.fromApi('super_admin'), UserRole.superAdmin);
      expect(UserRoleX.fromApi('superAdmin'), UserRole.superAdmin);
      expect(UserRoleX.fromApi('preparer'), UserRole.preparer);
      expect(UserRoleX.fromApi('unknown_role'), UserRole.operation);
    });
  });

  group('RbacEvaluator & kRoleCeilings', () {
    const superAdminUser = User(
      id: '1',
      name: 'Root',
      email: 'root@albar.com',
      role: UserRole.superAdmin,
    );
    const managerUser = User(
      id: '2',
      name: 'Mona',
      email: 'mona@albar.com',
      role: UserRole.manager,
    );
    const preparerUser = User(
      id: '3',
      name: 'Ali',
      email: 'ali@albar.com',
      role: UserRole.preparer,
    );

    test('super_admin bypasses all permission and feature-flag checks', () {
      const rbac = RbacEvaluator(
        user: superAdminUser,
        permissions: {},
        featureFlags: {'import_export': false, 'analytics': false},
      );
      expect(rbac.isSuperAdmin, isTrue);
      expect(rbac.can('users:delete'), isTrue);
      expect(rbac.can('customers:create'), isTrue);
      expect(rbac.hasFeatureFlag('import_export'), isTrue);
      expect(rbac.defaultHomeRoute, AppRoutes.tenants);
    });

    test('honors Layer 2/3 revoked overrides even when within role ceiling', () {
      expect(isWithinRoleCeiling(UserRole.manager, 'customers:create'), isTrue);
      const rbac = RbacEvaluator(
        user: managerUser,
        permissions: {
          'customers:read': true,
          'customers:create': false,
          'analytics:read': true,
        },
      );
      expect(rbac.can('customers:read'), isTrue);
      expect(rbac.can('customers:create'), isFalse);
      expect(rbac.canAny(['customers:create', 'customers:read']), isTrue);
      expect(rbac.canAll(['customers:create', 'customers:read']), isFalse);
      expect(rbac.defaultHomeRoute, AppRoutes.dashboard);
    });

    test('preparer is blocked from purchase orders and lands on orders', () {
      const rbac = RbacEvaluator(
        user: preparerUser,
        permissions: {
          'inventory:read': true,
          'sales_orders:read_own': true,
          'sales_orders:prepare': true,
          'purchase_orders:read_own': true,
        },
      );
      expect(rbac.canViewPurchaseOrders, isFalse);
      expect(rbac.canViewSalesOrders, isTrue);
      expect(rbac.canViewDashboard, isFalse);
      expect(rbac.defaultHomeRoute, AppRoutes.orders);
    });

    test('featureAccess gates import/export by import_export tenant flag', () {
      const rbac = RbacEvaluator(
        user: managerUser,
        permissions: {
          'inventory:read': true,
          'inventory:import': true,
          'inventory:export': true,
        },
        featureFlags: {'import_export': false},
      );
      final access = rbac.access(RbacFeature.inventory);
      expect(access.canRead, isTrue);
      expect(access.canImport, isFalse);
      expect(access.canExport, isFalse);
    });
  });
}
