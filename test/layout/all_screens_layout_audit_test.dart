import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';

import 'package:albar_mobile/core/auth/auth_provider.dart';
import 'package:albar_mobile/core/network/api_client.dart';
import 'package:albar_mobile/core/widgets/forbidden_state_view.dart';
import 'package:albar_mobile/core/widgets/splash_screen.dart';
import 'package:albar_mobile/data/models/user.dart';

import 'package:albar_mobile/features/auth/login_screen.dart';
import 'package:albar_mobile/features/auth/setup_password_screen.dart';
import 'package:albar_mobile/features/dashboard/dashboard_screen.dart';
import 'package:albar_mobile/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:albar_mobile/features/inventory/presentation/screens/new_item_screen.dart';
import 'package:albar_mobile/features/lookups/data/models/lookup_item.dart';
import 'package:albar_mobile/features/lookups/presentation/screens/lookups_hub_screen.dart';
import 'package:albar_mobile/features/lookups/presentation/screens/lookup_list_screen.dart';
import 'package:albar_mobile/features/contacts/customers_screen.dart';
import 'package:albar_mobile/features/contacts/customer_form_screen.dart';
import 'package:albar_mobile/features/contacts/suppliers_screen.dart';
import 'package:albar_mobile/features/contacts/supplier_form_screen.dart';
import 'package:albar_mobile/features/sales_orders/sales_orders_screen.dart';
import 'package:albar_mobile/features/sales_orders/sales_order_form_screen.dart';
import 'package:albar_mobile/features/sales_orders/review_screen.dart';
import 'package:albar_mobile/features/sales_orders/painting_screen.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_orders_screen.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_order_form_screen.dart';
import 'package:albar_mobile/features/alerts/alerts_screen.dart';
import 'package:albar_mobile/features/notifications/notifications_screen.dart';
import 'package:albar_mobile/features/more/more_menu_screen.dart';
import 'package:albar_mobile/features/users/users_screen.dart';
import 'package:albar_mobile/features/roles/roles_permissions_screen.dart';
import 'package:albar_mobile/features/settings/settings_screen.dart';
import 'package:albar_mobile/features/settings/create_tenant_screen.dart';
import 'package:albar_mobile/features/tenants/presentation/tenants_list_screen.dart';

class _FakeStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _map = {};
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _map[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value != null) _map[key] = value;
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _map.remove(key);
  }
}

class _AdminAuthNotifier extends AuthNotifier {
  @override
  AuthState build() {
    return const AuthState(
      status: AuthStatus.authenticated,
      token: 'test-token',
      user: User(
        id: 'u-admin',
        name: 'Marcus Vance',
        email: 'admin@albar.test',
        role: UserRole.superAdmin,
        tenantId: 't-1',
        tenantSlug: 'albar-prod',
      ),
      permissionsLoaded: true,
    );
  }
}

Future<void> _pumpAndVerifyNoOverflow(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(360, 800),
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(_FakeStorage()),
        authProvider.overrideWith(_AdminAuthNotifier.new),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
        home: screen,
      ),
    ),
  );

  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final screens = <String, Widget Function()>{
    'LoginScreen (EN)': () => const LoginScreen(),
    'SetupPasswordScreen (token)': () => const SetupPasswordScreen(token: 'tok-123'),
    'SetupPasswordScreen (invalid)': () => const SetupPasswordScreen(token: null),
    'SplashScreen': () => const SplashScreen(),
    'AccessDeniedScreen': () => const AccessDeniedScreen(),
    'RouteNotFoundScreen': () => const RouteNotFoundScreen(location: '/unknown'),
    'DashboardScreen': () => const DashboardScreen(),
    'InventoryScreen': () => const InventoryScreen(),
    'NewItemScreen': () => const NewItemScreen(),
    'LookupsHubScreen': () => const LookupsHubScreen(),
    'LookupListScreen (colors)': () => const LookupListScreen(table: LookupTable.colors),
    'LookupListScreen (groups)': () => const LookupListScreen(table: LookupTable.groups),
    'CustomersScreen': () => const CustomersScreen(),
    'CustomerFormScreen': () => const CustomerFormScreen(customerId: 'new'),
    'SuppliersScreen': () => const SuppliersScreen(),
    'SupplierFormScreen': () => const SupplierFormScreen(supplierId: 'new'),
    'SalesOrdersScreen': () => const SalesOrdersScreen(),
    'SalesOrderFormScreen': () => const SalesOrderFormScreen(),
    'ReviewScreen': () => const ReviewScreen(orderId: 'so-1'),
    'PaintingScreen': () => const PaintingScreen(orderId: 'so-1'),
    'PurchaseOrdersScreen': () => const PurchaseOrdersScreen(),
    'PurchaseOrderFormScreen': () => const PurchaseOrderFormScreen(),
    'AlertsScreen': () => const AlertsScreen(),
    'NotificationsScreen': () => const NotificationsScreen(),
    'MoreMenuScreen': () => const MoreMenuScreen(),
    'UsersScreen': () => const UsersScreen(),
    'RolesPermissionsScreen': () => const RolesPermissionsScreen(),
    'TenantsListScreen': () => const TenantsListScreen(),
    'CreateTenantScreen': () => const CreateTenantScreen(),
    'SettingsScreen (company)': () => const SettingsScreen(initialTab: 'company'),
    'SettingsScreen (account)': () => const SettingsScreen(initialTab: 'account'),
    'SettingsScreen (security)': () => const SettingsScreen(initialTab: 'security'),
    'SettingsScreen (alerts)': () => const SettingsScreen(initialTab: 'alerts'),
    'SettingsScreen (machinery)': () => const SettingsScreen(initialTab: 'machinery'),
    'SettingsScreen (billing)': () => const SettingsScreen(initialTab: 'billing'),
  };

  group('360x800 Compact Phone Layout & Overflow Audit (LTR)', () {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} renders with zero overflows at 360x800', (tester) async {
        await _pumpAndVerifyNoOverflow(tester, entry.value(), size: const Size(360, 800));
      });
    }
  });

  group('412x915 S26 Ultra RTL Arabic Layout Audit', () {
    final rtlScreens = <String, Widget Function()>{
      'LoginScreen (AR)': () => const LoginScreen(),
      'DashboardScreen (AR)': () => const DashboardScreen(),
      'InventoryScreen (AR)': () => const InventoryScreen(),
      'LookupsHubScreen (AR)': () => const LookupsHubScreen(),
      'SettingsScreen Account (AR)': () => const SettingsScreen(initialTab: 'account'),
      'MoreMenuScreen (AR)': () => const MoreMenuScreen(),
    };

    for (final entry in rtlScreens.entries) {
      testWidgets('${entry.key} renders with zero overflows at 412x915 RTL', (tester) async {
        await _pumpAndVerifyNoOverflow(
          tester,
          entry.value(),
          size: const Size(412, 915),
          locale: const Locale('ar'),
        );
      });
    }
  });
}
