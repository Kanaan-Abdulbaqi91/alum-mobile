import '../auth/auth_provider.dart';
import '../auth/rbac.dart';
import 'app_routes.dart';

/// Pure function evaluating auth + RBAC redirects for GoRouter.
/// Tested directly in unit tests without needing a widget tree.
String? evaluateRouteGuard({
  required String location,
  required String path,
  required Map<String, String> queryParams,
  required AuthState authState,
  required RbacEvaluator rbac,
}) {
  final isPublicAuth = path == AppRoutes.login || path.startsWith(AppRoutes.setupPassword);
  final isSplash = path == AppRoutes.splash;

  // 1. Wait on splash while hydrating initial token
  if (authState.status == AuthStatus.initializing) {
    if (isPublicAuth || isSplash) return null;
    return AppRoutes.splash;
  }

  // 2. Hydration error stays on splash so user can retry or sign out
  if (authState.status == AuthStatus.hydrationError) {
    if (isPublicAuth || isSplash) return null;
    return AppRoutes.splash;
  }

  // 3. Unauthenticated users go to /login (except public auth routes)
  if (!authState.isAuthenticated) {
    if (isPublicAuth) return null;
    return AppRoutes.login;
  }

  // 4. Authenticated users leave /login and /splash for their role-aware home
  if (path == AppRoutes.login || isSplash) {
    return rbac.defaultHomeRoute;
  }

  // 5. Always allow /access-denied, /more, /settings, /notifications
  if (path == AppRoutes.accessDenied ||
      path == AppRoutes.more ||
      path == AppRoutes.notifications ||
      path == '/settings') {
    return null;
  }

  // 6. Super Admin routes
  if (path.startsWith(AppRoutes.tenants) || path == '/settings/create-tenant') {
    return rbac.isSuperAdmin ? null : AppRoutes.accessDenied;
  }

  // 7. Route-level RBAC checks
  if (path == AppRoutes.dashboard) {
    if (rbac.isSuperAdmin) return AppRoutes.tenants;
    return rbac.canViewDashboard ? null : rbac.defaultHomeRoute;
  }

  if (path == AppRoutes.inventoryNew) {
    return rbac.can('inventory:create') ? null : AppRoutes.accessDenied;
  }
  if (path == AppRoutes.inventoryEdit) {
    return rbac.can('inventory:update') ? null : AppRoutes.accessDenied;
  }
  if (path.startsWith(AppRoutes.inventory)) {
    return rbac.can('inventory:read') ? null : AppRoutes.accessDenied;
  }

  if (path == '/orders/sales/form') {
    final isEdit = queryParams['id'] != null && queryParams['id']!.isNotEmpty;
    final perm = isEdit ? 'sales_orders:update' : 'sales_orders:create';
    return rbac.can(perm) ? null : AppRoutes.accessDenied;
  }
  if (path.contains('/orders/sales/') && path.endsWith('/preparation')) {
    return rbac.can('sales_orders:prepare') ? null : AppRoutes.accessDenied;
  }
  if (path.contains('/orders/sales/') && path.endsWith('/review')) {
    return rbac.can('sales_orders:approve') ? null : AppRoutes.accessDenied;
  }
  if (path == '/orders/purchase/form') {
    final isEdit = queryParams['id'] != null && queryParams['id']!.isNotEmpty;
    final perm = isEdit ? 'purchase_orders:update' : 'purchase_orders:create';
    return rbac.can(perm) ? null : AppRoutes.accessDenied;
  }
  if (path.startsWith('/orders/purchase')) {
    return rbac.canViewPurchaseOrders ? null : AppRoutes.accessDenied;
  }
  if (path.startsWith(AppRoutes.orders)) {
    final tab = queryParams['tab'];
    if (tab == 'purchase' || tab == '1') {
      return rbac.canViewPurchaseOrders ? null : AppRoutes.accessDenied;
    }
    return (rbac.canViewSalesOrders || rbac.canViewPurchaseOrders)
        ? null
        : AppRoutes.accessDenied;
  }

  if (path == AppRoutes.alerts) {
    return rbac.canViewAlerts ? null : AppRoutes.accessDenied;
  }

  if (path == '/customers/form') {
    final isEdit = queryParams['id'] != null && queryParams['id'] != 'new';
    return rbac.can(isEdit ? 'customers:update' : 'customers:create')
        ? null
        : AppRoutes.accessDenied;
  }
  if (path.startsWith(AppRoutes.customers)) {
    return rbac.can('customers:read') ? null : AppRoutes.accessDenied;
  }

  if (path == '/suppliers/form' || path == '/suppliers/new') {
    final isEdit = queryParams['id'] != null && queryParams['id'] != 'new';
    return rbac.can(isEdit ? 'suppliers:update' : 'suppliers:create')
        ? null
        : AppRoutes.accessDenied;
  }
  if (path.startsWith(AppRoutes.suppliers)) {
    return rbac.can('suppliers:read') ? null : AppRoutes.accessDenied;
  }

  if (path.startsWith(AppRoutes.lookups)) {
    final segments = path.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2) {
      final table = segments[1];
      return rbac.can('$table:read') ? null : AppRoutes.accessDenied;
    }
    return rbac.canViewAnyLookup ? null : AppRoutes.accessDenied;
  }

  if (path == '/users/form') {
    final isEdit = queryParams['id'] != null && queryParams['id'] != 'new';
    final allowed = rbac.hasFeatureFlag('user_management') &&
        rbac.can(isEdit ? 'users:update' : 'users:create');
    return allowed ? null : AppRoutes.accessDenied;
  }
  if (path.startsWith(AppRoutes.users)) {
    final allowed = rbac.hasFeatureFlag('user_management') && rbac.can('users:read');
    return allowed ? null : AppRoutes.accessDenied;
  }

  if (path.startsWith(AppRoutes.roles)) {
    return rbac.can('permissions:read') ? null : AppRoutes.accessDenied;
  }

  return null;
}
