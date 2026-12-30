import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/features/contacts/customers_screen.dart';
import 'package:albar_mobile/features/contacts/customer_form_screen.dart';

void main() {
  testWidgets('CustomersScreen renders header, KPI strip, search, filter chips, and customer cards', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CustomersScreen(),
        ),
      ),
    );

    // Initial pump & resolve async futures
    await tester.pumpAndSettle();

    // Verify Sticky App Bar elements
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('Commercial'), findsOneWidget);
    expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

    // Verify Page Header
    expect(find.text('COMMERCIAL & CLIENTS'), findsOneWidget);
    expect(find.text('Customer Directory'), findsOneWidget);
    expect(find.text('New Customer'), findsOneWidget);

    // Verify 3-Column Metric KPI Strip
    expect(find.text('TOTAL ACCTS'), findsOneWidget);
    expect(find.text('ACTIVE ORDERS'), findsOneWidget);
    expect(find.text('EXPOSURE'), findsOneWidget);
    expect(find.text('34'), findsWidgets);
    expect(find.text('Live'), findsOneWidget);

    // Verify Search bar hint
    expect(find.text('Search by name, account #, or manager...'), findsOneWidget);

    // Verify Filter chips
    expect(find.text('ALL'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('CREDIT HOLD'), findsOneWidget);
    expect(find.text('VIP PARTNERS'), findsOneWidget);

    // Verify primary customer cards from Stitch
    expect(find.text('Gulf Tower Construction'), findsOneWidget);
    expect(find.text('Al Futtaim Glass & Aluminum'), findsOneWidget);
    expect(find.text('Credit Hold'), findsWidgets);
    expect(find.text('Good Standing'), findsWidgets);
    expect(find.text('100% Capped'), findsWidgets);
    expect(find.text('Review Credit'), findsWidgets);
    expect(find.text('View Ledger'), findsWidgets);
  });

  testWidgets('Filtering by CREDIT HOLD shows only hold accounts and Review Credit CTAs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CustomersScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap CREDIT HOLD chip
    await tester.tap(find.text('CREDIT HOLD'));
    await tester.pumpAndSettle();

    // Gulf Tower Construction (Hold) should be present
    expect(find.text('Gulf Tower Construction'), findsOneWidget);
    // Active only account should not be visible
    expect(find.text('Dubai Metal Fabricators'), findsNothing);
    // Review credit button should be visible
    expect(find.text('Review Credit'), findsWidgets);
  });

  testWidgets('Searching non-existent query displays empty state and reset button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CustomersScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Enter search text that matches nothing
    await tester.enterText(find.byType(TextField).first, 'XYZ9999NONEXISTENT');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('No Customers Found'), findsOneWidget);
    expect(find.text('Reset Filters & Search'), findsOneWidget);

    // Tap Reset
    await tester.tap(find.text('Reset Filters & Search'));
    await tester.pumpAndSettle();

    expect(find.text('Gulf Tower Construction'), findsOneWidget);
  });

  testWidgets('CustomerFormScreen renders all Stitch sections and Save Customer button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CustomerFormScreen(customerId: 'new'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('New Customer'), findsOneWidget);
    expect(find.text('PLANT-01'), findsOneWidget);
    expect(find.text('Add New Customer'), findsOneWidget);
    expect(find.text('Corporate B2B'), findsOneWidget);
    expect(find.text('Individual Fabricator'), findsOneWidget);

    // Section headers
    expect(find.text('Corporate Identity'), findsOneWidget);
    expect(find.text('Communication & Logistics Bay'), findsOneWidget);
    expect(find.text('Credit & Tax Compliance'), findsOneWidget);
    expect(find.text('Architectural Specialties & Handling'), findsOneWidget);

    // Buttons
    expect(find.text('Save Draft'), findsOneWidget);
    expect(find.text('Save Customer'), findsOneWidget);
  });
}
