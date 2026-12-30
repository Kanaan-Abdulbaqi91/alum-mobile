import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_provider.dart';
import '../auth/rbac.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/forbidden_state_view.dart';
import '../widgets/splash_screen.dart';
import 'app_routes.dart';
import 'route_guards.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/setup_password_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/inventory/presentation/screens/inventory_item_detail_screen.dart';
import '../../features/inventory/presentation/screens/new_item_screen.dart';
import '../../features/inventory/data/models/item_model.dart';
import '../../features/orders/orders_screen.dart';

import '../../features/sales_orders/sales_order_form_screen.dart';
import '../../features/sales_orders/sales_order_detail_screen.dart';
import '../../features/sales_orders/preparation_screen.dart';
import '../../features/sales_orders/review_screen.dart';
import '../../features/sales_orders/painting_screen.dart';
import '../../features/purchase_orders/purchase_order_form_screen.dart';
import '../../features/purchase_orders/purchase_order_detail_screen.dart';
import '../../features/alerts/alerts_screen.dart';
import '../../features/more/more_menu_screen.dart';
import '../../features/contacts/customers_screen.dart';
import '../../features/contacts/customer_form_screen.dart';
import '../../features/contacts/suppliers_screen.dart';
import '../../features/contacts/supplier_dossier_screen.dart';
import '../../features/contacts/supplier_form_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/create_tenant_screen.dart';
import '../../features/tenants/presentation/tenants_list_screen.dart';
import '../../features/tenants/presentation/tenant_detail_screen.dart';
import '../../features/users/users_screen.dart';
import '../../features/users/user_form_screen.dart';
import '../../features/roles/roles_permissions_screen.dart';
import '../../features/lookups/data/models/lookup_item.dart';
import '../../features/lookups/presentation/screens/lookups_hub_screen.dart';
import '../../features/lookups/presentation/screens/lookup_list_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _inventoryNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'inventory');
final _ordersNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'orders');
final _alertsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'alerts');
final _moreNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'more');

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    errorBuilder: (context, state) => RouteNotFoundScreen(location: state.uri.toString()),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final rbac = ref.read(rbacProvider);
      return evaluateRouteGuard(
        location: state.uri.toString(),
        path: state.uri.path,
        queryParams: state.uri.queryParameters,
        authState: authState,
        rbac: rbac,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => LoginScreen(
          passwordSet: state.uri.queryParameters['passwordSet'] == '1',
        ),
      ),
      GoRoute(
        path: AppRoutes.setupPassword,
        builder: (context, state) => SetupPasswordScreen(
          token: state.uri.queryParameters['token'],
        ),
      ),
      GoRoute(
        path: AppRoutes.accessDenied,
        builder: (context, state) => const AccessDeniedScreen(),
      ),

      // Canonical & legacy redirects
      GoRoute(
        path: '/sales-orders',
        redirect: (context, state) => AppRoutes.salesOrdersList(),
      ),
      GoRoute(
        path: '/sales_orders',
        redirect: (context, state) => AppRoutes.salesOrdersList(),
      ),
      GoRoute(
        path: '/orders/sales',
        redirect: (context, state) => AppRoutes.salesOrdersList(),
      ),
      GoRoute(
        path: '/sales-orders/create',
        redirect: (context, state) => AppRoutes.salesOrderNew(),
      ),
      GoRoute(
        path: '/purchase-orders',
        redirect: (context, state) => AppRoutes.purchaseOrdersList(),
      ),
      GoRoute(
        path: '/purchase_orders',
        redirect: (context, state) => AppRoutes.purchaseOrdersList(),
      ),
      GoRoute(
        path: '/purchase/form',
        redirect: (context, state) =>
            '/orders/purchase/form${state.uri.hasQuery ? '?${state.uri.query}' : ''}',
      ),
      GoRoute(
        path: '/purchase/detail',
        redirect: (context, state) =>
            '/orders/purchase/detail${state.uri.hasQuery ? '?${state.uri.query}' : ''}',
      ),
      GoRoute(
        path: '/more/customers',
        redirect: (context, state) => AppRoutes.customers,
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _inventoryNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.inventory,
                builder: (context, state) => InventoryScreen(
                  initialTab: state.uri.queryParameters['tab'],
                  initialSearch: state.uri.queryParameters['search'],
                  initialColorId: state.uri.queryParameters['colorId'],
                  initialLocationId: state.uri.queryParameters['locationId'],
                  initialSystemId: state.uri.queryParameters['systemId'],
                  initialGroupId: state.uri.queryParameters['groupId'],
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const NewItemScreen(),
                  ),
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => NewItemScreen(
                      item: state.extra is ItemModel ? state.extra as ItemModel : null,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => InventoryItemDetailScreen(
                      itemId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _ordersNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => OrdersScreen(
                  initialTab: state.uri.queryParameters['tab'] == 'purchase' ||
                          state.uri.queryParameters['tab'] == '1'
                      ? 1
                      : 0,
                ),
                routes: [
                  GoRoute(
                    path: 'sales/form',
                    builder: (context, state) => SalesOrderFormScreen(
                      orderId: state.uri.queryParameters['id'],
                    ),
                  ),
                  GoRoute(
                    path: 'sales/detail',
                    builder: (context, state) => SalesOrderDetailScreen(
                      orderId: state.uri.queryParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'sales/preparation',
                    builder: (context, state) => PreparationScreen(
                      orderId: state.uri.queryParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'sales/review',
                    builder: (context, state) => ReviewScreen(
                      orderId: state.uri.queryParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'sales/painting',
                    builder: (context, state) => PaintingScreen(
                      orderId: state.uri.queryParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'sales/:id',
                    builder: (context, state) => SalesOrderDetailScreen(
                      orderId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'preparation',
                        builder: (context, state) => PreparationScreen(
                          orderId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'review',
                        builder: (context, state) => ReviewScreen(
                          orderId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'painting',
                        builder: (context, state) => PaintingScreen(
                          orderId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'purchase/form',
                    builder: (context, state) => PurchaseOrderFormScreen(
                      orderId: state.uri.queryParameters['id'],
                      itemId: state.uri.queryParameters['itemId'],
                      initialQty: double.tryParse(state.uri.queryParameters['qty'] ?? ''),
                      supplierId: state.uri.queryParameters['supplierId'],
                      fromAlerts: state.uri.queryParameters['fromAlerts'],
                    ),
                  ),
                  GoRoute(
                    path: 'purchase/detail',
                    builder: (context, state) => PurchaseOrderDetailScreen(
                      orderId: state.uri.queryParameters['id'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'purchase/:id',
                    builder: (context, state) => PurchaseOrderDetailScreen(
                      orderId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _alertsNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.alerts,
                builder: (context, state) => const AlertsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _moreNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MoreMenuScreen(),
              ),
              GoRoute(
                path: AppRoutes.customers,
                builder: (context, state) => const CustomersScreen(),
                routes: [
                  GoRoute(
                    path: 'form',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => CustomerFormScreen(
                      customerId: state.uri.queryParameters['id'] ?? 'new',
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.suppliers,
                builder: (context, state) => const SuppliersScreen(),
                routes: [
                  GoRoute(
                    path: 'form',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => SupplierFormScreen(
                      supplierId: state.uri.queryParameters['id'] ?? 'new',
                    ),
                  ),
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SupplierFormScreen(
                      supplierId: 'new',
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => SupplierDossierScreen(
                      supplierId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const NotificationsScreen(),
              ),
              GoRoute(
                path: '/settings',
                builder: (context, state) => SettingsScreen(
                  initialTab: state.uri.queryParameters['tab'],
                ),
                routes: [
                  GoRoute(
                    path: 'create-tenant',
                    builder: (context, state) => const CreateTenantScreen(),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.tenants,
                builder: (context, state) => const TenantsListScreen(),
                routes: [
                  GoRoute(
                    path: 'create',
                    builder: (context, state) => const CreateTenantScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => TenantDetailScreen(
                      tenantId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.users,
                builder: (context, state) => const UsersScreen(),
                routes: [
                  GoRoute(
                    path: 'form',
                    builder: (context, state) => UserFormScreen(
                      userId: state.uri.queryParameters['id'] ?? 'new',
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: AppRoutes.roles,
                builder: (context, state) => const RolesPermissionsScreen(),
              ),
              GoRoute(
                path: AppRoutes.lookups,
                builder: (context, state) => const LookupsHubScreen(),
                routes: [
                  GoRoute(
                    path: ':table',
                    builder: (context, state) => LookupListScreen(
                      table: LookupTable.fromPath(state.pathParameters['table'] ?? 'systems'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.listen(authProvider, (previous, next) {
    router.refresh();
  });

  return router;
});
