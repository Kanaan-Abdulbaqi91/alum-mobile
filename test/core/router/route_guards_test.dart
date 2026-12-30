import 'package:albar_mobile/core/auth/auth_provider.dart';
import 'package:albar_mobile/core/auth/rbac.dart';
import 'package:albar_mobile/core/router/app_routes.dart';
import 'package:albar_mobile/core/router/route_guards.dart';
import 'package:albar_mobile/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const preparer = User(id: '1', name: 'Ali', email: 'ali@x.com', role: UserRole.preparer);
  const admin = User(id: '2', name: 'Sara', email: 'sara@x.com', role: UserRole.admin);
  const superAdmin = User(id: '3', name: 'Root', email: 'root@x.com', role: UserRole.superAdmin);

  test('initializing redirects protected routes to splash', () {
    const auth = AuthState(status: AuthStatus.initializing);
    const rbac = RbacEvaluator(user: null, permissions: {});
    expect(
      evaluateRouteGuard(
        location: '/dashboard',
        path: '/dashboard',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      AppRoutes.splash,
    );
  });

  test('unauthenticated redirects to login but allows setup-password', () {
    const auth = AuthState(status: AuthStatus.unauthenticated);
    const rbac = RbacEvaluator(user: null, permissions: {});
    expect(
      evaluateRouteGuard(
        location: '/inventory',
        path: '/inventory',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      AppRoutes.login,
    );
    expect(
      evaluateRouteGuard(
        location: '/setup-password?token=abc',
        path: '/setup-password',
        queryParams: const {'token': 'abc'},
        authState: auth,
        rbac: rbac,
      ),
      isNull,
    );
  });

  test('preparer blocked from users, roles, tenants, and PO form', () {
    const perms = {
      'inventory:read': true,
      'sales_orders:read_own': true,
      'sales_orders:prepare': true,
    };
    const auth = AuthState(
      status: AuthStatus.authenticated,
      token: 'jwt',
      user: preparer,
      permissions: perms,
      permissionsLoaded: true,
    );
    const rbac = RbacEvaluator(user: preparer, permissions: perms);

    expect(
      evaluateRouteGuard(
        location: '/users',
        path: '/users',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      AppRoutes.accessDenied,
    );
    expect(
      evaluateRouteGuard(
        location: '/roles',
        path: '/roles',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      AppRoutes.accessDenied,
    );
    expect(
      evaluateRouteGuard(
        location: '/orders/purchase/form',
        path: '/orders/purchase/form',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      AppRoutes.accessDenied,
    );
    expect(
      evaluateRouteGuard(
        location: '/orders/sales/123/preparation',
        path: '/orders/sales/123/preparation',
        queryParams: const {},
        authState: auth,
        rbac: rbac,
      ),
      isNull,
    );
  });

  test('admin cannot access /tenants; super_admin can', () {
    const adminAuth = AuthState(
      status: AuthStatus.authenticated,
      token: 'jwt',
      user: admin,
      permissions: {'analytics:read': true, 'users:read': true},
      permissionsLoaded: true,
    );
    const adminRbac = RbacEvaluator(
      user: admin,
      permissions: {'analytics:read': true, 'users:read': true},
    );
    expect(
      evaluateRouteGuard(
        location: '/tenants',
        path: '/tenants',
        queryParams: const {},
        authState: adminAuth,
        rbac: adminRbac,
      ),
      AppRoutes.accessDenied,
    );

    const saAuth = AuthState(
      status: AuthStatus.authenticated,
      token: 'jwt',
      user: superAdmin,
      permissions: {},
      permissionsLoaded: true,
    );
    const saRbac = RbacEvaluator(user: superAdmin, permissions: {});
    expect(
      evaluateRouteGuard(
        location: '/tenants',
        path: '/tenants',
        queryParams: const {},
        authState: saAuth,
        rbac: saRbac,
      ),
      isNull,
    );
  });
}
