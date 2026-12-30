import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/features/contacts/supplier_form_screen.dart';

void main() {
  Widget buildTestWidget({String supplierId = 'new'}) {
    return ProviderScope(
      child: MaterialApp(
        home: SupplierFormScreen(supplierId: supplierId),
      ),
    );
  }

  testWidgets('SupplierFormScreen renders all Stitch Design System components', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Fixed Top Bar
    expect(find.text('New Supplier'), findsOneWidget);
    expect(find.text('Plant 04 · Procurement'), findsOneWidget);

    // Progress Header & Context Anchor
    expect(find.text('Tier-1 Supply Chain • Plant 04'), findsOneWidget);
    expect(find.text('v4.9 Kernel'), findsOneWidget);
    expect(find.text('Register New Supplier'), findsOneWidget);
    expect(find.text('Step 1 of 1'), findsOneWidget);
    expect(find.text('System Routing: Direct Sync'), findsOneWidget);

    // Section A: Corporate Entity
    expect(find.text('Corporate Entity'), findsOneWidget);
    expect(find.text('Sec A'), findsOneWidget);
    expect(find.text('VENDOR CODE'), findsOneWidget);
    expect(find.text('LIFECYCLE STATUS'), findsOneWidget);
    expect(find.text('Active (Approved)'), findsOneWidget);
    expect(find.text('Tier-1 Direct Smelter Supplier'), findsOneWidget);
    expect(find.text('High Cap'), findsOneWidget);

    // Section B: Liaison & Communications
    expect(find.text('Liaison & Communications'), findsOneWidget);
    expect(find.text('Sec B'), findsOneWidget);
    expect(find.text('Job Title'), findsOneWidget);
    expect(find.text('Logistics WhatsApp'), findsOneWidget);

    // Section C: Commercial Terms & Tax
    expect(find.text('Commercial Terms & Tax'), findsOneWidget);
    expect(find.text('Sec C'), findsOneWidget);
    expect(find.text('STANDARD LEAD TIME'), findsOneWidget);
    expect(find.text('Direct melt-to-billet cycle'), findsOneWidget);
    expect(find.text('FTA Valid / ZATCA Compliant'), findsOneWidget);

    // Section D: Facility & Offloading Logistics
    expect(find.text('Facility & Offloading Logistics'), findsOneWidget);
    expect(find.text('Sec D'), findsOneWidget);
    expect(find.text('Geo-Fenced Route'), findsOneWidget);
    expect(find.text('Primary Offloading Gate 02 (Heavy Haul)'), findsWidgets);
    expect(find.text('Forklift Side-Load'), findsOneWidget);
    expect(find.text('Tarped Trucks Only'), findsOneWidget);
    expect(find.text('6.5m Overhead Crane Clearance'), findsOneWidget);

    // Section E: Metallurgical Compliance
    expect(find.text('Metallurgical Compliance'), findsOneWidget);
    expect(find.text('Sec E'), findsOneWidget);
    expect(find.text('ASTM B221 (6063-T6)'), findsOneWidget);
    expect(find.text('Qualicoat Class 2'), findsOneWidget);
    expect(find.text('ISO 9001:2015'), findsOneWidget);
    expect(find.text('QA RECEIVING MANDATE'), findsOneWidget);
    expect(find.text('Specimen #SPC-6063-B'), findsOneWidget);
    expect(find.text('99.8% Pure'), findsOneWidget);

    // Sticky Bottom Action Bar
    expect(find.text('Save Draft'), findsOneWidget);
    expect(find.text('Create Supplier'), findsOneWidget);
  });

  testWidgets('Tapping Save Draft shows confirmation snackbar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap Save Draft
    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();

    // Snackbar should appear
    expect(find.text('Draft saved locally. Audit pipeline synced with Plant 04.'), findsOneWidget);
  });

  testWidgets('Incrementing and decrementing Lead Time adjusts days by 7', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Scroll to bring Section C lead time stepper into center of viewport
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -850));
    await tester.pumpAndSettle();

    expect(find.text('14 Days'), findsOneWidget);

    // Tap + to increment lead time
    final plusBtn = find.byIcon(Icons.add).first;
    await tester.tap(plusBtn);
    await tester.pumpAndSettle();
    expect(find.text('21 Days'), findsOneWidget);

    // Tap - to decrement lead time
    final minusBtn = find.byIcon(Icons.remove).first;
    await tester.tap(minusBtn);
    await tester.pumpAndSettle();
    expect(find.text('14 Days'), findsOneWidget);
  });

  testWidgets('Tapping Location Edit opens Adjust Smelter Location sheet', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Scroll down to bring Section D into center
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1050));
    await tester.pumpAndSettle();

    // Tap Edit
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();

    expect(find.text('Adjust Smelter Location'), findsOneWidget);
    expect(find.text('Confirm Location & Pin'), findsOneWidget);
  });

  testWidgets('Submitting incomplete form triggers validation error snackbar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap Create Supplier without filling legal name
    await tester.tap(find.text('Create Supplier'));
    await tester.pumpAndSettle();

    expect(find.text('Company / Smelter legal name is required'), findsWidgets);
  });
}
