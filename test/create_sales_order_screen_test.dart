import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/features/sales_orders/sales_order_form_screen.dart';
import 'package:albar_mobile/features/sales_orders/sales_order_form_provider.dart';

Widget createSalesOrderTestWidget() {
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
      home: CreateSalesOrderScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CreateSalesOrderScreen opens completely empty for a new sales order',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createSalesOrderTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // 1. Header
    expect(find.text('PLANT 04 · RIYADH INDUSTRIAL'), findsOneWidget);
    expect(find.text('Create Sales Order'), findsOneWidget);

    // 2. Stepper Ribbon
    expect(find.text('DETAILS'), findsOneWidget);
    expect(find.text('COATING'), findsOneWidget);
    expect(find.text('REVIEW'), findsOneWidget);

    // 3. Operational Context Pill: defaults to #SO-AUTO-NEW
    expect(find.text('#SO-AUTO-NEW'), findsOneWidget);
    expect(find.text('AUTO'), findsOneWidget);
    expect(find.text('Live Stock Sync'), findsOneWidget);

    // 4. Card 1: Client & Commercial starts empty
    expect(find.text('Client & Commercial'), findsOneWidget);
    expect(find.text('Search customer by name, CR, or email...'), findsOneWidget);
    expect(find.text('SELECT'), findsOneWidget);
    expect(find.text('Packaging Directives'), findsOneWidget);

    // 5. Card 2: Powder Coating Treatment starts disabled
    expect(find.text('Powder Coating Treatment'), findsOneWidget);

    // 6. Card 3: Line Items starts empty with clear guidance
    expect(find.text('Order Items'), findsOneWidget);
    expect(find.text('Add Item'), findsOneWidget);
    expect(find.text('No items added yet'), findsOneWidget);
    expect(find.text('Add profile extrusions to calculate live stock and mass'), findsOneWidget);
    expect(find.text('Add First Item'), findsOneWidget);

    // 7. Card 4: Batch Metrics shows zeroed metrics
    expect(find.text('Batch Metrics'), findsOneWidget);
    expect(find.text('No Items'), findsWidgets);
    expect(find.text('PROFILES'), findsOneWidget);
    expect(find.text('0 Lengths (0m)'), findsOneWidget);
    expect(find.text('HARDWARE'), findsOneWidget);
    expect(find.text('0 Rolls (0m)'), findsOneWidget);
    expect(find.text('TOTAL MASS'), findsOneWidget);
    expect(find.text('0.0 kg gross'), findsOneWidget);
    expect(find.text('EST FREIGHT'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('Estimated Order Total'), findsOneWidget);
    expect(find.text('\$0.00'), findsWidgets);

    // 8. Sticky Mobile Bottom Bar: $0.00 and 0 Items
    expect(find.text('0 Items · No Items'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Submit Order'), findsOneWidget);

    // Verify Submit button is disabled when empty
    final submitButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Submit Order'),
    );
    expect(submitButton.onPressed, isNull);
  });

  testWidgets('Adding an item updates calculations and opens CAD Spec Sheet Lightbox Dialog',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createSalesOrderTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify initially empty
    expect(find.text('No items added yet'), findsOneWidget);

    // Add item dynamically
    final container = ProviderScope.containerOf(tester.element(find.byType(CreateSalesOrderScreen)));
    container.read(salesOrderFormProvider.notifier).addItemWithDetails(
      itemId: 'item-tb-s65',
      itemLabel: 'Thermal Break Sliding Sash Profile',
      code: 'ALB-TB-S65-BLK',
      locationName: 'Bay B-04',
      availableQty: 180,
      height: 6.50,
      quantity: 24,
      unitWeight: 4.85,
      notes: '45° miter cuts on corners 1-4 · Saw Station 2',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify item card is displayed
    expect(find.text('Thermal Break Sliding Sash Profile'), findsOneWidget);
    expect(find.text('24 pcs'), findsOneWidget);
    expect(find.text('No items added yet'), findsNothing);

    // Tap the CAD zoom icon on the item
    final zoomIcon = find.byIcon(Icons.zoom_in).first;
    expect(zoomIcon, findsOneWidget);
    await tester.tap(zoomIcon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify CAD Spec Sheet Lightbox Dialog appears
    expect(find.text('CAD SPEC SHEET'), findsOneWidget);
    expect(find.text('Pinch to zoom'), findsOneWidget);
    expect(find.text('NOMINAL LENGTH'), findsOneWidget);
    expect(find.text('METRIC DENSITY'), findsOneWidget);

    // Close the dialog
    final closeBtn = find.byIcon(Icons.close);
    await tester.tap(closeBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('CAD SPEC SHEET'), findsNothing);
  });

  testWidgets('Incrementing and decrementing ordered quantity updates calculation state',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createSalesOrderTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Add item
    final container = ProviderScope.containerOf(tester.element(find.byType(CreateSalesOrderScreen)));
    container.read(salesOrderFormProvider.notifier).addItemWithDetails(
      itemId: 'item-tb-s65',
      itemLabel: 'Thermal Break Sliding Sash Profile',
      code: 'ALB-TB-S65-BLK',
      locationName: 'Bay B-04',
      availableQty: 180,
      height: 6.50,
      quantity: 24,
      unitWeight: 4.85,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('24 pcs'), findsOneWidget);

    // Tap + to increment quantity
    final addIcon = find.byIcon(Icons.add).at(1); // at 0 is + Add Line Item button
    await tester.tap(addIcon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('25 pcs'), findsOneWidget);

    // Tap - to decrement quantity
    final removeIcon = find.byIcon(Icons.remove).first;
    await tester.tap(removeIcon);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('24 pcs'), findsOneWidget);
  });
}
