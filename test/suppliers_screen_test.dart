import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:albar_mobile/features/contacts/suppliers_screen.dart';

void main() {
  testWidgets('SuppliersScreen renders header, KPI strip, customs alert, filter chips, and supplier cards', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SuppliersScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Sticky Glassmorphic Top App Bar
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('Procurement'), findsOneWidget);
    expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

    // Verify Page Header & CTA Button
    expect(find.text('PROCUREMENT & VENDORS'), findsOneWidget);
    expect(find.text('Supplier Registry'), findsOneWidget);
    expect(find.text('Add Supplier'), findsOneWidget);

    // Verify 4-Column Metric KPI Strip
    expect(find.text('Active Vendors'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Open POs'), findsOneWidget);
    expect(find.text('Inbound'), findsOneWidget);
    expect(find.text('Billet Inflow'), findsOneWidget);
    expect(find.text('850'), findsOneWidget);
    expect(find.text('MT'), findsOneWidget);
    expect(find.text('On-Time Rate'), findsOneWidget);
    expect(find.text('98.4%'), findsOneWidget);

    // Verify Live Customs Clearing Inbound Alert
    expect(find.text('Live Customs Clearing'), findsOneWidget);
    expect(find.text('King Abdulaziz Port · 4 Containers'), findsOneWidget);
    expect(find.text('Track'), findsOneWidget);

    // Verify Search hint
    expect(find.text('Filter by supplier name, alloy, or SKU code...'), findsOneWidget);

    // Verify Horizontal Filter Chips
    expect(find.text('All (16)'), findsOneWidget);
    expect(find.text('Billet Foundries (4)'), findsOneWidget);
    expect(find.text('Chemical & Powder (5)'), findsOneWidget);
    expect(find.text('Hardware (7)'), findsOneWidget);

    // Verify Primary Cards from Stitch
    expect(find.text('Alba Aluminum Smelter'), findsOneWidget);
    expect(find.text('#VND-101'), findsOneWidget);
    expect(find.text('Create PO'), findsWidgets);

    // Scroll to inspect next cards
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Emirates Extrusions & Smelting LLC'), findsOneWidget);
    expect(find.text('#VND-102'), findsOneWidget);
  });

  testWidgets('Filtering by Chemical & Powder category updates cards feed', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SuppliersScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Scroll horizontal chips list to bring Chemical & Powder into view
    await tester.drag(find.text('All (16)'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chemical & Powder (5)'));
    await tester.pumpAndSettle();

    // Chemical suppliers should be displayed
    expect(find.text('Jotun Industrial Coatings'), findsOneWidget);

    // Billet foundries should NOT be displayed
    expect(find.text('Alba Aluminum Smelter'), findsNothing);
  });

  testWidgets('Searching non-existent query displays empty state and reset button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SuppliersScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Enter search text that matches nothing
    await tester.enterText(find.byType(TextField).first, 'XYZ9999NONEXISTENT');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // Empty state text
    expect(find.text('No suppliers found'), findsOneWidget);
    expect(find.text('Reset Filters'), findsOneWidget);

    // Tap Reset Filters
    await tester.ensureVisible(find.text('Reset Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Filters'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // Scroll back to top
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
    await tester.pumpAndSettle();

    // Feed restored
    expect(find.text('Alba Aluminum Smelter'), findsWidgets);
  });

  testWidgets('Tapping notification button on header redirects to notifications page', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));

    final router = GoRouter(
      initialLocation: '/suppliers',
      routes: [
        GoRoute(
          path: '/suppliers',
          builder: (context, state) => const SuppliersScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const Scaffold(
            body: Text('Notifications Screen Destination'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
        ),
      ),
    );

    await tester.pumpAndSettle();

    final notificationBtn = find.byIcon(Icons.notifications_outlined);
    expect(notificationBtn, findsOneWidget);

    await tester.tap(notificationBtn);
    await tester.pumpAndSettle();

    expect(find.text('Notifications Screen Destination'), findsOneWidget);
  });
}
