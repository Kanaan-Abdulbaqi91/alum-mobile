import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user.dart';
import '../router/app_routes.dart';
import 'auth_provider.dart';

/// In-scope RBAC features mirroring backend/src/lib/rbac.ts (calculator excluded).
enum RbacFeature {
  users,
  permissions,
  inventory,
  salesOrders,
  purchaseOrders,
  customers,
  suppliers,
  colors,
  systems,
  locations,
  groups,
  companies,
  analytics,
}

extension RbacFeatureX on RbacFeature {
  String get key {
    switch (this) {
      case RbacFeature.users:
        return 'users';
      case RbacFeature.permissions:
        return 'permissions';
      case RbacFeature.inventory:
        return 'inventory';
      case RbacFeature.salesOrders:
        return 'sales_orders';
      case RbacFeature.purchaseOrders:
        return 'purchase_orders';
      case RbacFeature.customers:
        return 'customers';
      case RbacFeature.suppliers:
        return 'suppliers';
      case RbacFeature.colors:
        return 'colors';
      case RbacFeature.systems:
        return 'systems';
      case RbacFeature.locations:
        return 'locations';
      case RbacFeature.groups:
        return 'groups';
      case RbacFeature.companies:
        return 'companies';
      case RbacFeature.analytics:
        return 'analytics';
    }
  }

  String get displayLabel {
    switch (this) {
      case RbacFeature.users:
        return 'Users';
      case RbacFeature.permissions:
        return 'Permissions';
      case RbacFeature.inventory:
        return 'Inventory';
      case RbacFeature.salesOrders:
        return 'Sales Orders';
      case RbacFeature.purchaseOrders:
        return 'Purchase Orders';
      case RbacFeature.customers:
        return 'Customers';
      case RbacFeature.suppliers:
        return 'Suppliers';
      case RbacFeature.colors:
        return 'Colors';
      case RbacFeature.systems:
        return 'Systems';
      case RbacFeature.locations:
        return 'Locations';
      case RbacFeature.groups:
        return 'Groups';
      case RbacFeature.companies:
        return 'Companies';
      case RbacFeature.analytics:
        return 'Analytics';
    }
  }
}

enum RbacAction {
  create,
  read,
  readOwn,
  update,
  delete,
  approve,
  prepare,
  receive,
  importData,
  exportData,
}

extension RbacActionX on RbacAction {
  String get key {
    switch (this) {
      case RbacAction.create:
        return 'create';
      case RbacAction.read:
        return 'read';
      case RbacAction.readOwn:
        return 'read_own';
      case RbacAction.update:
        return 'update';
      case RbacAction.delete:
        return 'delete';
      case RbacAction.approve:
        return 'approve';
      case RbacAction.prepare:
        return 'prepare';
      case RbacAction.receive:
        return 'receive';
      case RbacAction.importData:
        return 'import';
      case RbacAction.exportData:
        return 'export';
    }
  }
}

String permKey(RbacFeature feature, RbacAction action) => '${feature.key}:${action.key}';

const Map<UserRole, int> kRoleRank = {
  UserRole.superAdmin: 100,
  UserRole.admin: 80,
  UserRole.manager: 60,
  UserRole.reviewer: 50,
  UserRole.operation: 40,
  UserRole.preparer: 30,
};

bool hasRoleOrAbove(UserRole userRole, UserRole requiredRole) {
  return (kRoleRank[userRole] ?? 0) >= (kRoleRank[requiredRole] ?? 999);
}

const Set<UserRole> _allRoles = {
  UserRole.superAdmin,
  UserRole.admin,
  UserRole.manager,
  UserRole.reviewer,
  UserRole.operation,
  UserRole.preparer,
};

const Set<UserRole> _adminPlus = {UserRole.superAdmin, UserRole.admin};
const Set<UserRole> _managerPlus = {UserRole.superAdmin, UserRole.admin, UserRole.manager};
const Set<UserRole> _reviewerPlus = {
  UserRole.superAdmin,
  UserRole.admin,
  UserRole.manager,
  UserRole.reviewer,
};
const Set<UserRole> _opsAndManagerPlus = {
  UserRole.superAdmin,
  UserRole.admin,
  UserRole.manager,
  UserRole.operation,
};
const Set<UserRole> _allExceptPreparer = {
  UserRole.superAdmin,
  UserRole.admin,
  UserRole.manager,
  UserRole.reviewer,
  UserRole.operation,
};
const Set<UserRole> _preparerAndManagerPlus = {
  UserRole.superAdmin,
  UserRole.admin,
  UserRole.manager,
  UserRole.preparer,
};

/// Exact Layer-1 Role Ceilings mirroring backend/src/lib/rbac.ts (55 in-scope keys).
const Map<String, Set<UserRole>> kRoleCeilings = {
  // Users (4)
  'users:create': _adminPlus,
  'users:read': _adminPlus,
  'users:update': _adminPlus,
  'users:delete': _adminPlus,

  // Permissions (2)
  'permissions:read': _adminPlus,
  'permissions:update': _adminPlus,

  // Inventory (7)
  'inventory:read': _allRoles,
  'inventory:create': _opsAndManagerPlus,
  'inventory:update': _opsAndManagerPlus,
  'inventory:delete': _managerPlus,
  'inventory:import': _opsAndManagerPlus,
  'inventory:export': _opsAndManagerPlus,
  'inventory:approve': _managerPlus,

  // Sales Orders (7)
  'sales_orders:read_own': _allRoles,
  'sales_orders:read': _allExceptPreparer,
  'sales_orders:create': _opsAndManagerPlus,
  'sales_orders:update': _opsAndManagerPlus,
  'sales_orders:delete': _managerPlus,
  'sales_orders:approve': _reviewerPlus,
  'sales_orders:prepare': _preparerAndManagerPlus,

  // Purchase Orders (7)
  'purchase_orders:read_own': _allRoles,
  'purchase_orders:read': _allExceptPreparer,
  'purchase_orders:create': _opsAndManagerPlus,
  'purchase_orders:update': _opsAndManagerPlus,
  'purchase_orders:delete': _managerPlus,
  'purchase_orders:approve': _managerPlus,
  'purchase_orders:receive': _reviewerPlus,

  // Customers (4)
  'customers:read': _allRoles,
  'customers:create': _opsAndManagerPlus,
  'customers:update': _opsAndManagerPlus,
  'customers:delete': _managerPlus,

  // Suppliers (4)
  'suppliers:read': _allRoles,
  'suppliers:create': _opsAndManagerPlus,
  'suppliers:update': _opsAndManagerPlus,
  'suppliers:delete': _managerPlus,

  // Lookups: Colors, Systems, Locations, Groups, Companies (5 * 4 = 20)
  'colors:read': _allRoles,
  'colors:create': _managerPlus,
  'colors:update': _managerPlus,
  'colors:delete': _managerPlus,

  'systems:read': _allRoles,
  'systems:create': _managerPlus,
  'systems:update': _managerPlus,
  'systems:delete': _managerPlus,

  'locations:read': _allRoles,
  'locations:create': _managerPlus,
  'locations:update': _managerPlus,
  'locations:delete': _managerPlus,

  'groups:read': _allRoles,
  'groups:create': _managerPlus,
  'groups:update': _managerPlus,
  'groups:delete': _managerPlus,

  'companies:read': _allRoles,
  'companies:create': _managerPlus,
  'companies:update': _managerPlus,
  'companies:delete': _managerPlus,

  // Analytics (1)
  'analytics:read': _reviewerPlus,
};

bool isWithinRoleCeiling(UserRole role, String permission) {
  if (role == UserRole.superAdmin) return true;
  final allowed = kRoleCeilings[permission];
  if (allowed == null) return false;
  return allowed.contains(role);
}

class FeatureAccess {
  final bool canCreate;
  final bool canRead;
  final bool canReadOwn;
  final bool canUpdate;
  final bool canDelete;
  final bool canApprove;
  final bool canPrepare;
  final bool canReceive;
  final bool canImport;
  final bool canExport;

  const FeatureAccess({
    this.canCreate = false,
    this.canRead = false,
    this.canReadOwn = false,
    this.canUpdate = false,
    this.canDelete = false,
    this.canApprove = false,
    this.canPrepare = false,
    this.canReceive = false,
    this.canImport = false,
    this.canExport = false,
  });

  bool get canView => canRead || canReadOwn;
}

class RbacEvaluator {
  final User? user;
  final Map<String, bool> permissions;
  final Map<String, bool> featureFlags;

  const RbacEvaluator({
    required this.user,
    required this.permissions,
    this.featureFlags = kDefaultTenantFeatureFlags,
  });

  bool get isAuthenticated => user != null;
  bool get isSuperAdmin => user?.role == UserRole.superAdmin;
  bool get isAdminOrAbove => user != null && hasRoleOrAbove(user!.role, UserRole.admin);

  /// Evaluates the backend-resolved 3-layer permission map directly (with
  /// super_admin bypass), ensuring Layer 2 (role) and Layer 3 (user) revokes
  /// are strictly honored.
  bool can(String permission) {
    if (user == null) return false;
    if (isSuperAdmin) return true;
    return permissions[permission] == true;
  }

  bool canFeature(RbacFeature feature, RbacAction action) => can(permKey(feature, action));

  bool canAny(Iterable<String> perms) {
    if (user == null) return false;
    if (isSuperAdmin) return true;
    return perms.any((p) => permissions[p] == true);
  }

  bool canAll(Iterable<String> perms) {
    if (user == null) return false;
    if (isSuperAdmin) return true;
    return perms.every((p) => permissions[p] == true);
  }

  bool hasFeatureFlag(String flag) => isSuperAdmin || (featureFlags[flag] ?? true);

  /// Backend purchase-orders.ts explicitly blocks preparer from GET /purchase-orders.
  bool get canViewPurchaseOrders {
    if (user == null) return false;
    if (isSuperAdmin) return true;
    if (user!.role == UserRole.preparer) return false;
    return canAny(const ['purchase_orders:read', 'purchase_orders:create']);
  }

  bool get canViewSalesOrders {
    if (user == null) return false;
    if (isSuperAdmin) return true;
    return canAny(const ['sales_orders:read', 'sales_orders:read_own']);
  }

  bool get canViewDashboard {
    if (user == null) return false;
    if (isSuperAdmin) return false; // Super Admin lands on Tenants portal
    return can('analytics:read') && hasFeatureFlag('analytics');
  }

  bool get canViewAlerts {
    if (user == null) return false;
    if (isSuperAdmin) return false;
    return can('inventory:read') && hasFeatureFlag('low_stock_alerts');
  }

  bool get canViewAnyLookup {
    return canAny(const [
      'colors:read',
      'systems:read',
      'locations:read',
      'groups:read',
      'companies:read',
    ]);
  }

  /// Role-aware default landing route after login or when clicking "Go to Home".
  String get defaultHomeRoute {
    if (user == null) return AppRoutes.login;
    if (isSuperAdmin) return AppRoutes.tenants;
    if (canViewDashboard) return AppRoutes.dashboard;
    if (canViewSalesOrders || canViewPurchaseOrders) return AppRoutes.orders;
    if (can('inventory:read')) return AppRoutes.inventory;
    return AppRoutes.more;
  }

  FeatureAccess access(RbacFeature feature) => FeatureAccess(
        canCreate: canFeature(feature, RbacAction.create),
        canRead: canFeature(feature, RbacAction.read),
        canReadOwn: canFeature(feature, RbacAction.readOwn),
        canUpdate: canFeature(feature, RbacAction.update),
        canDelete: canFeature(feature, RbacAction.delete),
        canApprove: canFeature(feature, RbacAction.approve),
        canPrepare: canFeature(feature, RbacAction.prepare),
        canReceive: canFeature(feature, RbacAction.receive),
        canImport: canFeature(feature, RbacAction.importData) && hasFeatureFlag('import_export'),
        canExport: canFeature(feature, RbacAction.exportData) && hasFeatureFlag('import_export'),
      );
}

final rbacProvider = Provider<RbacEvaluator>((ref) {
  final auth = ref.watch(authProvider);
  return RbacEvaluator(
    user: auth.user,
    permissions: auth.permissions,
    featureFlags: auth.featureFlags,
  );
});

final canPermissionProvider = Provider.family<bool, String>((ref, permission) {
  return ref.watch(rbacProvider).can(permission);
});

final featureAccessProvider = Provider.family<FeatureAccess, RbacFeature>((ref, feature) {
  return ref.watch(rbacProvider).access(feature);
});

final defaultHomeRouteProvider = Provider<String>((ref) {
  return ref.watch(rbacProvider).defaultHomeRoute;
});
