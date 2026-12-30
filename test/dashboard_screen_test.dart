import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/features/dashboard/dashboard_screen.dart';
import 'package:albar_mobile/features/dashboard/dashboard_provider.dart';
import 'package:albar_mobile/data/models/alert_item.dart';
import 'package:albar_mobile/core/network/api_client.dart';
import 'package:albar_mobile/core/localization/locale_provider.dart';

class MockSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _storage = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _storage[key];
  }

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
    if (value != null) {
      _storage[key] = value;
    }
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
    _storage.remove(key);
  }
}

Widget createDashboardTestWidget({Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('he'),
      ],
      home: const DashboardScreen(),
    ),
  );
}

void main() {
  testWidgets('DashboardScreen renders all Stitch Precision Slate sections and components', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createDashboardTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. App Bar branding & Live status
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('ERP'), findsNothing);
    expect(find.text('EN'), findsOneWidget);

    // 2. Section A: Operational Welcome Header & Live Telemetry Pill
    expect(find.textContaining('Welcome back'), findsOneWidget);
    expect(find.textContaining('operational snapshot today'), findsOneWidget);
    expect(find.textContaining('LIVE SYNC:'), findsOneWidget);

    // 3. Section B: Quick Operations Action Bar
    expect(find.text('Scan Barcode'), findsOneWidget);
    expect(find.text('+ New Order'), findsWidgets);
    expect(find.text('+ Replenish PO'), findsOneWidget);
    expect(find.text('Reports / Logs'), findsOneWidget);

    // 4. Section C: Executive KPI Metric Cards (zero/real state when backend offline — no mock numbers)
    expect(find.text('Total Unique Items'), findsOneWidget);
    expect(find.text('Total Stock (Bars)'), findsOneWidget);
    expect(find.text('Fulfillment Rate'), findsOneWidget);
    expect(find.text('Low Stock Tasks'), findsOneWidget);
    expect(find.text('1,420'), findsNothing);
    expect(find.text('344,847'), findsNothing);
    expect(find.text('ACTIVE SHOP'), findsOneWidget);

    // 5. Section D: Consolidated Orders Feed & Filter Tabs
    expect(find.text('Recent Sales & Purchase Orders'), findsOneWidget);
    expect(find.text('All Orders'), findsOneWidget);
    expect(find.text('Sales Orders'), findsOneWidget);
    expect(find.text('Purchase Orders'), findsOneWidget);
    expect(find.text('Pending Review'), findsWidgets);

    // 6. Section E: Shortage Alerts Card
    expect(find.text('Critical Low-Stock Alerts'), findsOneWidget);
    expect(find.text('Trigger Replenish PO'), findsOneWidget);

    // 7. Section F: Live Store Status (Top Finish Batches & Warehouse Locations) + Recent Activity
    expect(find.text('Top Finish Batches'), findsOneWidget);
    expect(find.text('Warehouse Locations'), findsOneWidget);
    expect(find.text('Recent Activity'), findsOneWidget);

    // 8. Section G: FastCalc removed from Dashboard to match Web parity
    expect(find.text('FastCalc · Aluminum Run Estimator'), findsNothing);

    // 9. Section H: Persistent Floating Action Bar
    expect(find.text('Scan Item'), findsOneWidget);
    expect(find.text('New Order'), findsOneWidget);
  });

  testWidgets('Order tab filters switch smoothly without error', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createDashboardTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap 'Sales Orders' filter
    await tester.tap(find.text('Sales Orders'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Tap 'Purchase Orders' filter
    await tester.tap(find.text('Purchase Orders'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Scroll to and tap 'Pending Review' filter tab
    final pendingTab = find.text('Pending Review').first;
    await tester.ensureVisible(pendingTab);
    await tester.pump();
    await tester.tap(pendingTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Tap back to 'All Orders'
    final allOrdersTab = find.text('All Orders');
    await tester.ensureVisible(allOrdersTab);
    await tester.pump();
    await tester.tap(allOrdersTab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Dashboard hides removed FastCalc widget and shows live empty states offline', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createDashboardTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('FastCalc · Aluminum Run Estimator'), findsNothing);
    expect(find.text('Recent Activity'), findsOneWidget);
  });

  testWidgets('RTL rendering in Arabic locale displays correct localized names', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final seededAlert = AlertItem.fromJson({
      'id': 'a-rtl-1',
      'code': 'ALB-SFH-001',
      'name_en': 'Sliding Frame Head 6m',
      'name_ar': 'مسار إطار سحاب علوي ٦ م',
      'name_he': 'מסילה עליונה 6 מ',
      'quantity': 2,
      'reserved_quantity': 0,
      'low_stock_threshold': 20,
      'location_name': 'Bay A',
      'system_name': 'Klil 7000',
      'group_name': 'Profiles',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(MockSecureStorage()),
          dashboardNotifierProvider.overrideWith(
            () => _TestDashboardNotifier(
              DashboardState(
                isLoading: false,
                lastSyncTime: DateTime.now(),
                criticalAlerts: [seededAlert],
                totalAlertsCount: 1,
                criticalAlertsCount: 1,
              ),
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [Locale('en'), Locale('ar'), Locale('he')],
          home: DashboardScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Localized Arabic name should be displayed for top alert
    expect(find.text('مسار إطار سحاب علوي ٦ م'), findsOneWidget);
  });
}

class _TestDashboardNotifier extends DashboardNotifier {
  final DashboardState _initial;
  _TestDashboardNotifier(this._initial);

  @override
  DashboardState build() => _initial;
}
