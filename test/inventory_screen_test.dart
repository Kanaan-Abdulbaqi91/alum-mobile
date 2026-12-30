import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_order_form_screen.dart';
import 'package:albar_mobile/core/network/api_client.dart';
import 'package:albar_mobile/core/localization/locale_provider.dart';
import 'package:go_router/go_router.dart';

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

Widget createInventoryTestWidget({Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
      localeProvider.overrideWith(() => MockLocaleNotifier(locale)),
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
      home: const InventoryScreen(),
    ),
  );
}

Widget createInventoryTestWidgetWithRouter({String initialLocation = '/inventory', Locale locale = const Locale('en')}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/orders/purchase/form',
        builder: (context, state) => PurchaseOrderFormScreen(
          itemId: state.uri.queryParameters['itemId'],
        ),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
      localeProvider.overrideWith(() => MockLocaleNotifier(locale)),
    ],
    child: MaterialApp.router(
      routerConfig: router,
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
    ),
  );
}

class MockLocaleNotifier extends LocaleNotifier {
  final Locale _initial;
  MockLocaleNotifier(this._initial);

  @override
  Locale build() => _initial;
}

void main() {
  testWidgets('InventoryScreen renders all Stitch Precision Slate sections, sticky ribbon, cards, and offline banner', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. App Bar branding & Facility Telemetry
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('ERP'), findsNothing);
    expect(find.text('Plant 04 · Live'), findsNothing);

    // 2. Sticky Search & Filter Ribbon
    expect(find.byType(TextField), findsWidgets);
    expect(find.text('Scan SKU, Heat Lot, Bay or Name...'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_scanner_rounded), findsWidgets);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);

    // 3. Category Filter Chips Carousel
    expect(find.text('ALL STOCK'), findsOneWidget);
    expect(find.text('CRITICAL LOW'), findsWidgets); // Chip + card badges
    expect(find.text('RAW BILLETS'), findsOneWidget);

    // 4. Feed Telemetry Bar & Sort Selector
    expect(find.text('YARD INVENTORY FEED'), findsOneWidget);
    expect(find.textContaining('SORT:'), findsOneWidget);

    // 5. Critical Low Cards (Top of feed due to default SORT: CRITICAL)
    expect(find.textContaining('Thermal Break Polyamide Strips'), findsOneWidget);
    expect(find.text('BAY C-04'), findsOneWidget);
    expect(find.text('REORDER PR'), findsWidgets);

    // Scroll down to view Nominal Stock Card
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('Klil 2000 Extrusion Sash Profile'), findsOneWidget);
    expect(find.text('BAY B-02'), findsOneWidget);
    expect(find.text('KLIL 2000'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('QUICK TRANSFER'), findsWidgets);

    // Scroll further to view Offline Buffer Sync Footer Banner
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1000));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Offline Buffer Sync'), findsOneWidget);
    expect(find.text('SYNC NOW'), findsOneWidget);
  });

  testWidgets('Category chips filter the feed dynamically', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap CRITICAL LOW chip (the first occurrence in the category carousel)
    final criticalChip = find.text('CRITICAL LOW').first;
    expect(criticalChip, findsOneWidget);
    await tester.tap(criticalChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Nominal billet logs should not be in critical feed
    expect(find.textContaining('6063 Aluminum Billet Logs'), findsNothing);
    // Thermal break polyamide strips (critical low) should be visible
    expect(find.textContaining('Thermal Break Polyamide Strips'), findsOneWidget);
  });

  testWidgets('Tapping barcode scanner button opens scanner viewfinder modal with laser line', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap scanner trigger
    final scanTrigger = find.byIcon(Icons.qr_code_scanner_rounded).first;
    await tester.tap(scanTrigger);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Scanner bottom sheet should appear
    expect(find.text('Scan Barcode / QR Tag'), findsOneWidget);
    expect(find.text('Aim camera at SKU Barcode or Yard Bin QR Tag'), findsOneWidget);
    expect(find.text('QUICK TEST SAMPLES (STAGING / DEV):'), findsOneWidget);
    expect(find.text('LOT #BLT-24-9041'), findsOneWidget);
  });

  testWidgets('Tapping Quick Transfer button opens transfer dialog', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Drag down to bring the first nominal card with QUICK TRANSFER into view
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final transferBtn = find.text('QUICK TRANSFER').first;
    expect(transferBtn, findsOneWidget);
    await tester.tap(transferBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Dialog should appear
    expect(find.text('Quick Stock Transfer'), findsOneWidget);
    expect(find.text('DESTINATION YARD / BAY'), findsOneWidget);
    expect(find.text('CONFIRM TRANSFER'), findsOneWidget);
  });

  testWidgets('Inventory screen supports Arabic (ar) RTL layout seamlessly', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget(locale: const Locale('ar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Should display localized Arabic titles on top critical cards
    expect(find.textContaining('أشرطة كسر حراري بولياميد'), findsOneWidget);
    expect(find.textContaining('زوايا تجميع ألمنيوم مقواة'), findsOneWidget);

    // Secondary name shows English in italic
    expect(find.textContaining('Thermal Break Polyamide Strips'), findsOneWidget);
  });

  testWidgets('Tapping thumbnail opens InventoryImageLightbox with zoom and blueprint fallback', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap first item thumbnail zoom icon
    final zoomIcon = find.byIcon(Icons.zoom_in).first;
    await tester.tap(zoomIcon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Lightbox should appear with InteractiveViewer and specs pill
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('STORAGE BAY'), findsOneWidget);
    expect(find.text('SYSTEM/ALLOY'), findsOneWidget);
  });

  testWidgets('Tapping sort selector opens sort sheet and allows switching sort', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Sort Selector
    final sortSelector = find.textContaining('SORT:').first;
    await tester.tap(sortSelector);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Sort sheet options
    expect(find.text('Sort Inventory Feed'), findsOneWidget);
    expect(find.text('CRITICAL LOW STOCK FIRST'), findsOneWidget);
    expect(find.text('QUANTITY: HIGH TO LOW'), findsOneWidget);

    // Select Quantity High to Low
    await tester.tap(find.text('QUANTITY: HIGH TO LOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Feed should now show high quantity first (e.g., 2,800 KG)
    expect(find.text('SORT: HIGH QTY'), findsOneWidget);

    // Advance 5 seconds to drain the 4-second toast timer
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Tapping 1-Tap REORDER PR on low-stock card routes to Purchase Order flow with pre-attached item', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createInventoryTestWidgetWithRouter());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // The top critical low card is Corner Cleats (24 PCS, lower than 88)
    final reorderBtn = find.text('REORDER PR').first;
    expect(reorderBtn, findsOneWidget);

    await tester.tap(reorderBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Should navigate to purchase order form screen with pre-attached item
    expect(find.text('New Purchase Order'), findsOneWidget);
    expect(find.text('KLIL-CLT-9000'), findsOneWidget);
  });
}
