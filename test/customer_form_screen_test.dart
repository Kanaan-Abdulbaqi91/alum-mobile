import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/features/contacts/customer_form_screen.dart';

void main() {
  Widget buildTestWidget({String customerId = 'new'}) {
    return ProviderScope(
      child: MaterialApp(
        home: CustomerFormScreen(customerId: customerId),
      ),
    );
  }

  testWidgets('CustomerFormScreen renders all Stitch Design System components', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Top Bar
    expect(find.text('New Customer'), findsOneWidget);
    expect(find.text('PLANT-01'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);

    // Slide-over Header & Draft Badge
    expect(find.text('COMMERCIAL CLIENT REGISTRY · PLANT 04'), findsOneWidget);
    expect(find.text('Add New Customer'), findsOneWidget);
    expect(find.text('DRAFT #4102'), findsOneWidget);

    // Segmented Toggle
    expect(find.text('Corporate B2B'), findsOneWidget);
    expect(find.text('Individual Fabricator'), findsOneWidget);

    // Section A
    expect(find.text('SECTION A'), findsOneWidget);
    expect(find.text('Corporate Identity'), findsOneWidget);
    expect(find.text('COMPANY TRADE NAME'), findsOneWidget);
    expect(find.text('PRIMARY COMMERCIAL REPRESENTATIVE'), findsOneWidget);

    // Section B
    expect(find.text('SECTION B'), findsOneWidget);
    expect(find.text('Communication & Logistics Bay'), findsOneWidget);
    expect(find.text('CORPORATE INVOICING EMAIL'), findsOneWidget);
    expect(find.text('+966'), findsWidgets);
    expect(find.text('WHATSAPP DISPATCH LINE'), findsOneWidget);
    expect(find.text('Automated Waybills'), findsOneWidget);
    expect(find.text('FACTORY DELIVERY ADDRESS'), findsOneWidget);

    // Section C
    expect(find.text('SECTION C'), findsOneWidget);
    expect(find.text('Credit & Tax Compliance'), findsOneWidget);
    expect(find.text('COMMERCIAL REG. (CR)'), findsOneWidget);
    expect(find.text('15-DIGIT VAT ID'), findsOneWidget);
    expect(find.text('PAYMENT TERMS'), findsOneWidget);
    expect(find.textContaining('CREDIT CEILING'), findsOneWidget);

    // Section D
    expect(find.text('SECTION D'), findsOneWidget);
    expect(find.text('Architectural Specialties & Handling'), findsOneWidget);
    expect(find.text('Add Spec'), findsOneWidget);
    expect(find.text('Safety Critical'), findsOneWidget);
    expect(find.text('ISO-9001 Factory Batch Alignment'), findsOneWidget);

    // Bottom Execution Bar
    expect(find.text('Save Draft'), findsOneWidget);
    expect(find.text('Save Customer'), findsOneWidget);
  });

  testWidgets('Toggling between Corporate B2B and Individual Fabricator shifts form context', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Defaults to Corporate
    expect(find.text('COMPANY TRADE NAME'), findsOneWidget);
    expect(find.text('CR Registered'), findsOneWidget);
    expect(find.text('15-DIGIT VAT ID'), findsOneWidget);

    // Tap Individual Fabricator
    await tester.tap(find.text('Individual Fabricator'));
    await tester.pumpAndSettle();

    expect(find.text('WORKSHOP / FABRICATOR NAME'), findsOneWidget);
    expect(find.text('Independent'), findsOneWidget);
    expect(find.text('NATIONAL ID / IQAMA'), findsOneWidget);
    expect(find.text('WORKSHOP OWNER / LEAD CONTACT'), findsOneWidget);

    // Toggle back to Corporate B2B
    await tester.tap(find.text('Corporate B2B'));
    await tester.pumpAndSettle();

    expect(find.text('COMPANY TRADE NAME'), findsOneWidget);
    expect(find.text('15-DIGIT VAT ID'), findsOneWidget);
  });

  testWidgets('Validation errors appear on Save Customer if fields are invalid', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap Save Customer on clean empty create form -> trade name & email errors
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('Company trade name is required'), findsOneWidget);
    expect(find.text('Enter a valid commercial email address'), findsOneWidget);
  });

  testWidgets('Save Draft saves customer without strict validation', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap Save Draft
    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();

    // Verify draft snackbar
    expect(find.text('Customer draft saved successfully.'), findsOneWidget);
  });

  testWidgets('Tapping logistics hub card opens bay picker and selection updates corridor', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Scroll to Section B Logistics Hub
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    // Tap corridor card by key
    await tester.tap(find.byKey(const ValueKey('logistics_hub_card')));
    await tester.pumpAndSettle();

    expect(find.text('Select Logistics Unloading Bay'), findsOneWidget);
    expect(find.text('Gate A - Crane Offloading Bay'), findsOneWidget);

    // Tap Gate A
    await tester.tap(find.text('Gate A - Crane Offloading Bay'));
    await tester.pumpAndSettle();

    // Verify updated zone
    expect(find.text('Zone R-01'), findsOneWidget);
  });

  testWidgets('Tapping Add Spec opens capability dialog and adds custom specialty', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Scroll to Section D Add Spec button
    final addSpecFinder = find.text('Add Spec');
    await tester.ensureVisible(addSpecFinder);
    await tester.pumpAndSettle();

    // Tap Add Spec
    await tester.tap(addSpecFinder);
    await tester.pumpAndSettle();

    expect(find.text('Add Architectural Specialty'), findsOneWidget);
    expect(find.text('Pergola Louver System'), findsOneWidget);

    // Select Pergola Louver System chip
    await tester.tap(find.text('Pergola Louver System'));
    await tester.pumpAndSettle();

    // Tap Apply
    await tester.tap(find.text('Apply Specialty Directives'));
    await tester.pumpAndSettle();

    expect(find.text('Pergola Louver System'), findsOneWidget);
  });

  testWidgets('Dirty guard presents Global Confirmation Bottom Sheet on back press when modified', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Modify a field to trigger dirty state
    final tradeField = find.byType(TextFormField).first;
    await tester.enterText(tradeField, 'Al-Fakher Glazing Systems Co');
    await tester.pumpAndSettle();

    // Tap Back Arrow
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Global Confirmation Bottom Sheet should appear
    expect(find.text('Discard Unsaved Customer?'), findsOneWidget);
    expect(find.text('You have unsaved changes in this draft. Leaving now will discard newly entered client details.'), findsOneWidget);
    expect(find.text('Discard Changes'), findsOneWidget);
    expect(find.text('Keep Editing'), findsOneWidget);

    // Tap Keep Editing
    await tester.tap(find.text('Keep Editing'));
    await tester.pumpAndSettle();

    // Form should still be active
    expect(find.text('Al-Fakher Glazing Systems Co'), findsOneWidget);
  });
}
