import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/auth/rbac.dart';
import '../core/router/app_routes.dart';

class NavItemConfig {
  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final int? shellBranchIndex;
  final bool Function(RbacEvaluator rbac) isVisible;

  const NavItemConfig({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
    this.shellBranchIndex,
    required this.isVisible,
  });
}

class NavSectionConfig {
  final String title;
  final List<NavItemConfig> items;

  const NavSectionConfig({
    required this.title,
    required this.items,
  });
}

/// Primary bottom navigation destinations mapped to StatefulNavigationShell branches.
/// Branch indices in app_router.dart:
/// 0 = Home (/dashboard)
/// 1 = Inventory (/inventory)
/// 2 = Orders (/orders)
/// 3 = Alerts (/alerts)
/// 4 = More (/more, /customers, /suppliers, /users, /roles, /settings, /notifications, /tenants)
final bottomNavItemsProvider = Provider<List<NavItemConfig>>((ref) {
  final rbac = ref.watch(rbacProvider);

  if (rbac.isSuperAdmin) {
    return [
      NavItemConfig(
        id: 'tenants',
        label: 'Tenants',
        icon: Icons.domain_outlined,
        selectedIcon: Icons.domain_rounded,
        route: AppRoutes.tenants,
        shellBranchIndex: 4,
        isVisible: (r) => r.isSuperAdmin,
      ),
      NavItemConfig(
        id: 'more',
        label: 'More',
        icon: Icons.more_horiz_outlined,
        selectedIcon: Icons.more_horiz_rounded,
        route: AppRoutes.more,
        shellBranchIndex: 4,
        isVisible: (_) => true,
      ),
    ];
  }

  final all = <NavItemConfig>[
    NavItemConfig(
      id: 'dashboard',
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      route: AppRoutes.dashboard,
      shellBranchIndex: 0,
      isVisible: (r) => r.canViewDashboard,
    ),
    NavItemConfig(
      id: 'inventory',
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2_rounded,
      route: AppRoutes.inventory,
      shellBranchIndex: 1,
      isVisible: (r) => r.can('inventory:read'),
    ),
    NavItemConfig(
      id: 'orders',
      label: 'Orders',
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart_rounded,
      route: AppRoutes.orders,
      shellBranchIndex: 2,
      isVisible: (r) => r.canViewSalesOrders || r.canViewPurchaseOrders,
    ),
    NavItemConfig(
      id: 'alerts',
      label: 'Alerts',
      icon: Icons.warning_amber_outlined,
      selectedIcon: Icons.warning_rounded,
      route: AppRoutes.alerts,
      shellBranchIndex: 3,
      isVisible: (r) => r.canViewAlerts,
    ),
    NavItemConfig(
      id: 'more',
      label: 'More',
      icon: Icons.more_horiz_outlined,
      selectedIcon: Icons.more_horiz_rounded,
      route: AppRoutes.more,
      shellBranchIndex: 4,
      isVisible: (_) => true,
    ),
  ];

  final visible = all.where((item) => item.isVisible(rbac)).toList();
  // NavigationBar requires at least 2 destinations; always ensure >= 2 items
  if (visible.length < 2) {
    return [all[1], all.last];
  }
  return visible;
});

List<NavSectionConfig> _filterSections(List<NavSectionConfig> raw, RbacEvaluator rbac) {
  final result = <NavSectionConfig>[];
  for (final section in raw) {
    final visibleItems = section.items.where((i) => i.isVisible(rbac)).toList();
    if (visibleItems.isNotEmpty) {
      result.add(NavSectionConfig(title: section.title, items: visibleItems));
    }
  }
  return result;
}

/// Role-filtered sections for AppDrawer.
final drawerNavSectionsProvider = Provider<List<NavSectionConfig>>((ref) {
  final rbac = ref.watch(rbacProvider);

  if (rbac.isSuperAdmin) {
    return _filterSections([
      NavSectionConfig(
        title: 'Platform Administration',
        items: [
          NavItemConfig(
            id: 'tenants',
            label: 'Tenants',
            icon: Icons.domain_outlined,
            selectedIcon: Icons.domain_rounded,
            route: AppRoutes.tenants,
            isVisible: (r) => r.isSuperAdmin,
          ),
          NavItemConfig(
            id: 'create_tenant',
            label: 'Create Tenant',
            icon: Icons.add_business_outlined,
            selectedIcon: Icons.add_business_rounded,
            route: AppRoutes.tenantCreate,
            isVisible: (r) => r.isSuperAdmin,
          ),
          NavItemConfig(
            id: 'settings',
            label: 'Settings',
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            route: AppRoutes.settings(),
            isVisible: (_) => true,
          ),
        ],
      ),
    ], rbac);
  }

  return _filterSections([
    NavSectionConfig(
      title: 'Workspace',
      items: [
        NavItemConfig(
          id: 'dashboard',
          label: 'Dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          route: AppRoutes.dashboard,
          isVisible: (r) => r.canViewDashboard,
        ),
        NavItemConfig(
          id: 'inventory',
          label: 'Inventory',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          route: AppRoutes.inventory,
          isVisible: (r) => r.can('inventory:read'),
        ),
        NavItemConfig(
          id: 'lookups',
          label: 'Master Data & Lookups',
          icon: Icons.category_outlined,
          selectedIcon: Icons.category_rounded,
          route: AppRoutes.lookups,
          isVisible: (r) => r.canViewAnyLookup,
        ),
        NavItemConfig(
          id: 'alerts',
          label: 'Low-Stock Alerts',
          icon: Icons.warning_amber_outlined,
          selectedIcon: Icons.warning_rounded,
          route: AppRoutes.alerts,
          isVisible: (r) => r.canViewAlerts,
        ),
      ],
    ),
    NavSectionConfig(
      title: 'Orders',
      items: [
        NavItemConfig(
          id: 'sales_orders',
          label: 'Sales Orders',
          icon: Icons.shopping_cart_outlined,
          selectedIcon: Icons.shopping_cart_rounded,
          route: AppRoutes.salesOrdersList(),
          isVisible: (r) => r.canViewSalesOrders,
        ),
        NavItemConfig(
          id: 'purchase_orders',
          label: 'Purchase Orders',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long_rounded,
          route: AppRoutes.purchaseOrdersList(),
          isVisible: (r) => r.canViewPurchaseOrders,
        ),
      ],
    ),
    NavSectionConfig(
      title: 'Contacts & Companies',
      items: [
        NavItemConfig(
          id: 'lookups',
          label: 'Master Data & Lookups',
          icon: Icons.category_outlined,
          selectedIcon: Icons.category_rounded,
          route: AppRoutes.lookups,
          isVisible: (r) => r.canViewAnyLookup,
        ),
        NavItemConfig(
          id: 'customers',
          label: 'Customers',
          icon: Icons.people_outline,
          selectedIcon: Icons.people_rounded,
          route: AppRoutes.customers,
          isVisible: (r) => r.can('customers:read'),
        ),
        NavItemConfig(
          id: 'suppliers',
          label: 'Suppliers',
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
          route: AppRoutes.suppliers,
          isVisible: (r) => r.can('suppliers:read'),
        ),
      ],
    ),
    NavSectionConfig(
      title: 'System Administration',
      items: [
        NavItemConfig(
          id: 'users',
          label: 'Users',
          icon: Icons.manage_accounts_outlined,
          selectedIcon: Icons.manage_accounts_rounded,
          route: AppRoutes.users,
          isVisible: (r) => r.hasFeatureFlag('user_management') && r.can('users:read'),
        ),
        NavItemConfig(
          id: 'roles',
          label: 'Roles & Permissions',
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          route: AppRoutes.roles,
          isVisible: (r) => r.can('permissions:read'),
        ),
        NavItemConfig(
          id: 'notifications',
          label: 'Notifications',
          icon: Icons.notifications_outlined,
          selectedIcon: Icons.notifications_rounded,
          route: AppRoutes.notifications,
          isVisible: (_) => true,
        ),
        NavItemConfig(
          id: 'settings',
          label: 'Settings',
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings_rounded,
          route: AppRoutes.settings(),
          isVisible: (_) => true,
        ),
      ],
    ),
  ], rbac);
});

/// Role-filtered sections for MoreMenuScreen.
final moreMenuSectionsProvider = Provider<List<NavSectionConfig>>((ref) {
  final rbac = ref.watch(rbacProvider);

  if (rbac.isSuperAdmin) {
    return _filterSections([
      NavSectionConfig(
        title: 'Platform Administration',
        items: [
          NavItemConfig(
            id: 'tenants',
            label: 'Tenants',
            icon: Icons.domain_outlined,
            selectedIcon: Icons.domain_rounded,
            route: AppRoutes.tenants,
            isVisible: (r) => r.isSuperAdmin,
          ),
          NavItemConfig(
            id: 'create_tenant',
            label: 'Create Tenant',
            icon: Icons.add_business_outlined,
            selectedIcon: Icons.add_business_rounded,
            route: AppRoutes.tenantCreate,
            isVisible: (r) => r.isSuperAdmin,
          ),
          NavItemConfig(
            id: 'settings',
            label: 'Settings',
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            route: AppRoutes.settings(),
            isVisible: (_) => true,
          ),
        ],
      ),
    ], rbac);
  }

  return _filterSections([
    NavSectionConfig(
      title: 'Contacts & Companies',
      items: [
        NavItemConfig(
          id: 'lookups',
          label: 'Master Data & Lookups',
          icon: Icons.category_outlined,
          selectedIcon: Icons.category_rounded,
          route: AppRoutes.lookups,
          isVisible: (r) => r.canViewAnyLookup,
        ),
        NavItemConfig(
          id: 'customers',
          label: 'Customers',
          icon: Icons.people_outline,
          selectedIcon: Icons.people_rounded,
          route: AppRoutes.customers,
          isVisible: (r) => r.can('customers:read'),
        ),
        NavItemConfig(
          id: 'suppliers',
          label: 'Suppliers',
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
          route: AppRoutes.suppliers,
          isVisible: (r) => r.can('suppliers:read'),
        ),
      ],
    ),
    NavSectionConfig(
      title: 'System Administration',
      items: [
        NavItemConfig(
          id: 'users',
          label: 'Users',
          icon: Icons.manage_accounts_outlined,
          selectedIcon: Icons.manage_accounts_rounded,
          route: AppRoutes.users,
          isVisible: (r) => r.hasFeatureFlag('user_management') && r.can('users:read'),
        ),
        NavItemConfig(
          id: 'roles',
          label: 'Roles & Permissions',
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          route: AppRoutes.roles,
          isVisible: (r) => r.can('permissions:read'),
        ),
        NavItemConfig(
          id: 'settings',
          label: 'Settings',
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings_rounded,
          route: AppRoutes.settings(),
          isVisible: (_) => true,
        ),
        NavItemConfig(
          id: 'notifications',
          label: 'Notifications',
          icon: Icons.notifications_outlined,
          selectedIcon: Icons.notifications_rounded,
          route: AppRoutes.notifications,
          isVisible: (_) => true,
        ),
      ],
    ),
  ], rbac);
});
