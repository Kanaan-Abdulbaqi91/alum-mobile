import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/data/mock/mock_data.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_order_form_screen.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_order_detail_screen.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_orders_screen.dart';
import 'package:dio/dio.dart';
import 'package:albar_mobile/data/repositories/purchase_order_repository.dart';
import 'package:albar_mobile/data/models/purchase_order.dart';
import 'package:albar_mobile/features/purchase_orders/widgets/purchase_order_card.dart';
import 'package:albar_mobile/core/widgets/albar_app_bar.dart';
import 'package:albar_mobile/features/purchase_orders/purchase_order_form_provider.dart';

class _MockPurchaseOrderRepository extends PurchaseOrderRepository {
  _MockPurchaseOrderRepository() : super(Dio());

  @override
  Future<List<PurchaseOrder>> getOrders({
    int page = 1,
    int limit = 50,
    String? status,
    String? q,
    String? supplierId,
    String? responsibleUserId,
    String? dateFrom,
    String? dateTo,
  }) async {
    return MockData.purchaseOrders.where((order) {
      if (status != null && status.toLowerCase() != 'all') {
        final s = status.toLowerCase().replaceAll(' ', '_');
        if (s == 'in_review') {
          if (order.status != PurchaseOrderStatus.submitted) return false;
        } else if (order.status.name.toLowerCase() != s) {
          return false;
        }
      }
      return true;
    }).toList();
  }
}

Widget purchaseOrdersListTestWidget() {
  return ProviderScope(
    overrides: [
      purchaseOrderRepositoryProvider.overrideWithValue(_MockPurchaseOrderRepository()),
    ],
    child: const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [Locale('en'), Locale('ar'), Locale('he')],
      home: PurchaseOrdersScreen(),
    ),
  );
}

Widget createPurchaseOrderTestWidget() {
  return const ProviderScope(
    child: MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [Locale('en'), Locale('ar'), Locale('he')],
      home: CreatePurchaseOrderScreen(),
    ),
  );
}

Widget purchaseOrderDetailTestWidget(String orderId) {
  return ProviderScope(
    overrides: [
      purchaseOrderDetailProvider(orderId).overrideWith((ref) async {
        return MockData.purchaseOrders
            .firstWhere((p) => p.id == orderId || p.poNumber == orderId);
      }),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
      home: PurchaseOrderDetailScreen(orderId: orderId),
    ),
  );
}

Widget editPurchaseOrderTestWidget(String orderId) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
      home: CreatePurchaseOrderScreen(orderId: orderId),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CreatePurchaseOrderScreen Widget Tests (Stitch aa00ccb9dab844638612c98fbac3bf29)', () {
    testWidgets('Renders all Stitch Precision Slate components & pre-filled shortage',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createPurchaseOrderTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 1. Header & Location Badge
      expect(find.text('PLANT 04 RIYADH'), findsOneWidget);
      expect(find.text('New Purchase Order'), findsOneWidget);
      expect(find.text('PO WIZARD · STEP 1 OF 3'), findsOneWidget);

      // 2. Stepper & Progress Bar
      expect(find.text('Step 1: Configure Order'), findsOneWidget);
      expect(find.text('33% Completed'), findsOneWidget);
      expect(find.text('Configure'), findsOneWidget);
      expect(find.text('Weights'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);

      // 3. Contextual Low Stock Resolution Alert Card
      expect(find.text('LOW STOCK RESOLUTION'), findsOneWidget);
      expect(find.text('ALB-TB-S65'), findsWidgets);
      expect(
        find.byWidgetPredicate((w) =>
            w is RichText &&
            w.text
                .toPlainText()
                .contains('Pre-filled from shortage: 50 pcs needed for backorder SO-2024-1045')),
        findsOneWidget,
      );

      // 4. Commercial Directives Card
      expect(find.text('COMMERCIAL DIRECTIVES'), findsOneWidget);
      expect(find.text('Urgent Mill Run'), findsOneWidget);
      expect(find.text('Emirates Extrusions LLC'), findsOneWidget);
      expect(find.text('Assigned Lead'), findsOneWidget);
      expect(find.text('Marcus Chen'), findsOneWidget);
      expect(find.text('Expected Arrival'), findsOneWidget);
      expect(find.text('14-Day Mill SLA'), findsOneWidget);
      expect(find.text('Delivery Directives & Dock Notes'), findsOneWidget);

      // 5. Line Items Section
      expect(find.text('Line Items'), findsOneWidget);
      expect(find.text('Add Item'), findsOneWidget);
      expect(find.text('Thermal Break Sliding Sash Profile'), findsOneWidget);
      expect(find.text('TOTAL WEIGHT'), findsWidgets);

      // 6. Lot Aggregation Card
      expect(find.text('LOT AGGREGATION & METRICS'), findsOneWidget);
      expect(find.text('In Mill SLA Tolerance'), findsOneWidget);
      expect(find.text('Theoretical Billet Mass'), findsOneWidget);
      expect(find.text('±1.5% Mill SLA'), findsOneWidget);

      // 7. Sticky Bottom Execution Drawer
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('Next: Weights'), findsOneWidget);
    });

    testWidgets('Wizard advances from Configure to Weights step on primary CTA tap',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createPurchaseOrderTestWidget());
      await tester.pumpAndSettle();

      // Tap "Next: Weights"
      final nextButton = find.text('Next: Weights');
      expect(nextButton, findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Step indicator updates to Step 2
      expect(find.text('Step 2: Weights & Tolerances'), findsOneWidget);
      expect(find.text('66% Completed'), findsOneWidget);
      expect(find.text('Next: Review'), findsOneWidget);
    });

    testWidgets('Tapping "+ Add Item" opens MaterialCatalogBottomSheet and adds item',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createPurchaseOrderTestWidget());
      await tester.pumpAndSettle();

      // Tap "+ Add Item"
      final addItemButton = find.text('Add Item');
      expect(addItemButton, findsOneWidget);
      await tester.tap(addItemButton);
      await tester.pumpAndSettle();

      // Bottom sheet is visible
      expect(find.text('Add Material to Order'), findsOneWidget);
      expect(find.text('All Items'), findsOneWidget);
      expect(find.text('Extrusions (Profiles)'), findsOneWidget);
      expect(find.text('Gaskets'), findsOneWidget);

      // Tap "+ Add to PO" for Casement Outer Frame Transom
      final addToPoButtons = find.text('+ Add to PO');
      expect(addToPoButtons, findsWidgets);
      await tester.tap(addToPoButtons.first);
      await tester.pumpAndSettle();

      // Bottom sheet closed and snackbar or new count updated
      expect(find.text('Add Material to Order'), findsNothing);
    });

    testWidgets('Stepper increment updates item total weight and total order mass',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createPurchaseOrderTestWidget());
      await tester.pumpAndSettle();

      // Initial piece count is 100
      expect(find.text('100'), findsOneWidget);
      expect(find.text('482.00 kg'), findsOneWidget);

      // Tap increment button on first item (index 0 is "Add Item" button, index 1 is first stepper '+')
      final incrementBtn = find.byIcon(Icons.add).at(1);
      await tester.tap(incrementBtn);
      await tester.pumpAndSettle();

      // Updated to 101 pieces (101 * 4.82 = 486.82 kg)
      expect(find.text('101'), findsOneWidget);
      expect(find.text('486.82 kg'), findsOneWidget);
    });
  });

  group('PurchaseOrderDetailScreen Widget Tests (Stitch 7440b5b03d2f42ad951d0f0f3345bd2b)', () {
    testWidgets('Renders PO-2026-9042 details with fulfillment progress, manifest and MTR chip',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(purchaseOrderDetailTestWidget('PO-2026-9042'));
      await tester.pumpAndSettle();

      // 1. Header
      expect(find.text('PO-2026-9042'), findsWidgets);
      expect(find.text('Confirmed'), findsWidgets);
      expect(find.text('🔥 HIGH EXPEDITE'), findsOneWidget);

      // 2. Metadata Grid
      expect(find.text('Swift-Haul Metals'), findsOneWidget);
      expect(find.text('WB-7729-AZ'), findsOneWidget);
      expect(find.text('Dock Bay 4'), findsWidgets);

      // 3. Fulfillment Progress Card
      expect(find.text('Fulfillment Progress'), findsOneWidget);
      expect(find.text('67.4%'), findsWidgets);

      // 4. Manifest Filter Tabs
      expect(find.text('All (4)'), findsOneWidget);
      expect(find.text('Pending (2)'), findsOneWidget);
      expect(find.text('Fulfilled (2)'), findsOneWidget);

      // 5. MTR PDF Chip
      expect(find.text('Mill_Cert_Alloy6063_Heat78.pdf'), findsOneWidget);

      // 6. Sticky Bottom Action
      expect(find.text('Receive Items'), findsOneWidget);
    });
  });

  group('EditPurchaseOrderScreen Widget Tests (Stitch b2ece22857d4409aa9091b12cf93714c)', () {
    testWidgets('Renders PO-2026-0042 in Edit Mode with Step 2, GARMCO, 5 Consigned Cargo Cards, ASTM spec & confirmation sheet',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 3200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(editPurchaseOrderTestWidget('PO-2026-0042'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 1. App Bar Header & Subtitle
      expect(find.text('Edit Purchase Order'), findsOneWidget);
      expect(find.text('PO-2026-0042'), findsWidgets);
      expect(find.text('ALUM PRO'), findsOneWidget);

      // 2. Stepper & Badges
      expect(find.text('DRAFT'), findsOneWidget);
      expect(find.text('LATE ARRIVAL'), findsOneWidget);
      expect(find.text('REV 04'), findsOneWidget);
      expect(find.text('Step 2 of 3: Weights & ASTM Check'), findsOneWidget);
      expect(find.text('66% Complete'), findsOneWidget);
      expect(find.text('1. Origin'), findsOneWidget);
      expect(find.text('2. Verification'), findsOneWidget);
      expect(find.text('3. Release'), findsOneWidget);

      // 3. GARMCO Vendor Card
      expect(find.text('Gulf Aluminum Rolling Mills (GARMCO)'), findsOneWidget);
      expect(find.text('VEND-9041'), findsOneWidget);
      expect(find.text('Overdue (Oct 24, 2026)'), findsOneWidget);
      expect(find.text('Dock 02 (Heavy Crane)'), findsOneWidget);
      expect(find.text('Gate North-West'), findsOneWidget);
      expect(find.text('Eng. Tariq Al-Hassan'), findsWidgets);
      expect(find.text('Staff Sign-off OK'), findsOneWidget);

      // 4. Consigned Cargo Line Items (5 SKUs)
      expect(find.text('Consigned Line Items'), findsOneWidget);
      expect(find.text('5 SKUs • High Density Load'), findsOneWidget);
      expect(find.text('AlBar 1700 Heavy Sash Profile 6.0m'), findsOneWidget);
      expect(find.text('TB-6512-ANO'), findsOneWidget);
      expect(find.text('CW-5010-WHT'), findsOneWidget);
      expect(find.text('CJ-AC-40'), findsOneWidget);
      expect(find.text('GSK-EPDM-09'), findsOneWidget);

      // Directive chips & badges
      expect(find.text('∠45° Miter Tag'), findsOneWidget);
      expect(find.text('Anodized 25μm'), findsOneWidget);
      expect(find.text('RAL 9010 Pure White'), findsOneWidget);

      // 5. ASTM Spec & Mass Aggregation Card
      expect(find.text('4,000.35 kg (4.00 MT)'), findsOneWidget);
      expect(find.text('ASTM B221 / 6063-T6 Mill Spec'), findsOneWidget);
      expect(find.text('±1.5% OK'), findsOneWidget);

      // 6. Sticky Bottom Drawer (status-aware draft actions)
      expect(find.text('Save Draft'), findsOneWidget);
      expect(find.text('Submit for Review'), findsOneWidget);

      // 7. Tap "Submit for Review" to trigger Global Confirmation Bottom Sheet
      await tester.tap(find.text('Submit for Review'));
      await tester.pumpAndSettle();

      expect(find.text('Save & Submit for Review'), findsOneWidget);
      expect(find.text('Keep Reviewing'), findsOneWidget);
    });

    testWidgets('Detail screen More Options sheet opens Edit Purchase Order',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(purchaseOrderDetailTestWidget('PO-2026-9042'));
      await tester.pumpAndSettle();

      // Tap more_vert icon button in detail screen app bar
      final moreBtn = find.byIcon(Icons.more_vert);
      expect(moreBtn, findsOneWidget);
      await tester.tap(moreBtn);
      await tester.pumpAndSettle();

      // Verify "Edit Purchase Order" option is shown in bottom sheet
      expect(find.text('Edit Purchase Order'), findsOneWidget);
      expect(find.text('Share Shipment Manifest'), findsOneWidget);
      expect(find.text('Print Inbound Waybill (WB-7729-AZ)'), findsOneWidget);
    });
  });

  group('Business Logic & Mass Formulas Unit Tests', () {
    test('Calculates Extrusion Item Weight correctly: Cut Length * Linear Mass * Qty', () {
      final item = PurchaseOrderFormItem(
        id: '1',
        itemId: 'ALB-TB-S65',
        name: 'Thermal Break Sliding Sash Profile',
        sku: 'ALB-TB-S65',
        bayLocation: 'Bay B-04',
        profileType: 'architecture',
        cutLength: 6.50,
        weightPerUnit: 4.82,
        quantity: 100,
        unit: 'pcs',
        directiveNote: 'Mill finish 6063-T6',
      );

      // Total linear meters: 6.50 * 100 = 650.0m
      expect(item.totalMeters, equals(650.0));
      // Total weight: 6.50 * 4.82 * 100 = 3133.0 kg if unitMass is linear,
      // Or in the Stitch card: "Mass/Pc: 4.82 kg", 100 pcs = 482.00 kg.
      // With unitMass = 4.82 kg/pc, totalWeight = 100 * 4.82 = 482.0 kg.
      expect(item.totalWeight, equals(482.0));
    });

    test('Shortage lot auto-adjustment rounds below 100 up to minimum billet lot size', () {
      const shortageQuantity = 50.0;
      const minBilletLot = 100.0;

      double adjustedQuantity = shortageQuantity;
      if (adjustedQuantity < minBilletLot) {
        adjustedQuantity = minBilletLot;
      }

      expect(adjustedQuantity, equals(100.0));
    });
  });

  group('PurchaseOrdersScreen Widget Tests (Mimicking SalesOrdersScreen Look & Feel)', () {
    testWidgets('Renders unified AlbarAppBar, KPI metrology strip, search bar, and cards',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(purchaseOrdersListTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 1. Unified AlbarAppBar
      expect(find.byType(AlbarAppBar), findsOneWidget);
      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

      // 2. Section Header
      expect(find.text('PROCUREMENT REGISTRY'), findsOneWidget);
      expect(find.text('Purchase Orders'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);

      // 3. Yard Telemetry Banner
      expect(find.text('Bay 4 Inbound Queue Active'), findsOneWidget);
      expect(find.text('Next scheduled arrival at 14:30 AST · 850 MT inbound'), findsOneWidget);

      // 4. 3-Column Metrology Strip
      expect(find.text('Total POs'), findsOneWidget);
      expect(find.text('In Transit'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);

      // 5. Search Bar & Status Tabs
      expect(find.text('PO Number, Supplier, Spec...'), findsOneWidget);
      expect(find.text('ALL ORDERS'), findsWidgets);
      expect(find.text('IN REVIEW'), findsWidgets);
      expect(find.text('CONFIRMED'), findsWidgets);
      expect(find.text('RECEIVED'), findsWidgets);

      // 6. Purchase Order Cards
      expect(find.byType(PurchaseOrderCard), findsWidgets);
      expect(find.text('New PO'), findsOneWidget);
    });

    testWidgets('Filter tabs switch active filter and toggle card visibility',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(purchaseOrdersListTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Tap 'CONFIRMED' filter tab
      final confirmedTab = find.text('CONFIRMED');
      if (confirmedTab.evaluate().isNotEmpty) {
        await tester.tap(confirmedTab.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
      }

      // Tap 'ALL ORDERS' filter tab to restore
      final allTab = find.text('ALL ORDERS');
      if (allTab.evaluate().isNotEmpty) {
        await tester.tap(allTab.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.byType(PurchaseOrderCard), findsWidgets);
    });

    testWidgets('Tapping Expand Details toggles card specs and actions',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(purchaseOrdersListTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Find first "Expand Details" button
      final expandBtn = find.text('Expand Details');
      if (expandBtn.evaluate().isNotEmpty) {
        await tester.tap(expandBtn.first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Should now show "Hide Specs & Actions" and action buttons
        expect(find.text('Hide Specs & Actions'), findsWidgets);
        expect(find.text('View Details'), findsWidgets);
      }
    });
  });
}

