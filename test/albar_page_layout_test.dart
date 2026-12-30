import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/core/widgets/albar_app_bar.dart';
import 'package:albar_mobile/core/widgets/albar_page_layout.dart';
import 'package:albar_mobile/core/providers/plant_provider.dart';

void main() {
  group('AlbarAppBar & AlbarPageLayout Tests', () {
    testWidgets('AlbarAppBar renders logo, brand, module tag, and plant selector in Root Mode', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: AlbarAppBar(
                moduleTag: 'OPERATIONS',
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Brand Logo Asset, title, and module tag
      expect(find.byKey(const Key('albar-header-logo')), findsOneWidget);
      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('OPERATIONS'), findsOneWidget);
      expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

      // Verify standard actions: Localization (shown always), Notifications, Avatar
      expect(find.byIcon(Icons.translate), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('AlbarAppBar switches to Detail Mode when showBackButton is true with page title', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      bool backPressed = false;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: AlbarAppBar(
                title: 'Order #PO-2024-001',
                moduleTag: 'PURCHASE ORDER',
                showBackButton: true,
                onBackTap: () {
                  backPressed = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // In Detail Mode, the back button and title should be visible
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('Order #PO-2024-001'), findsOneWidget);
      expect(find.text('PURCHASE ORDER'), findsOneWidget);

      // Verify localization button is shown always (including Detail Mode)
      expect(find.byIcon(Icons.translate), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      expect(backPressed, isTrue);
    });

    testWidgets('AlbarAppBar renders Alum Pro and does not render plant subtitle', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              appBar: AlbarAppBar(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);
    });

    testWidgets('AlbarPageLayout renders pinned header, subHeader slot, body, and sticky bottom bar', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      bool refreshTriggered = false;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: AlbarPageLayout(
              moduleTag: 'TEST MODULE',
              subHeader: Container(
                key: const Key('test-subheader'),
                height: 48,
                color: Colors.grey.shade200,
                child: const Center(child: Text('Subheader Segmented Tabs')),
              ),
              bottomBar: Container(
                key: const Key('test-bottombar'),
                height: 56,
                color: Colors.blue.shade100,
                child: const Center(child: Text('Sticky Submit Action Bar')),
              ),
              onRefresh: () async {
                refreshTriggered = true;
              },
              body: const Column(
                children: [
                  Text('Middle Content Card 1'),
                  Text('Middle Content Card 2'),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('TEST MODULE'), findsOneWidget);

      // Verify Subheader Slot
      expect(find.byKey(const Key('test-subheader')), findsOneWidget);
      expect(find.text('Subheader Segmented Tabs'), findsOneWidget);

      // Verify Middle Body
      expect(find.text('Middle Content Card 1'), findsOneWidget);
      expect(find.text('Middle Content Card 2'), findsOneWidget);

      // Verify Bottom Bar
      expect(find.byKey(const Key('test-bottombar')), findsOneWidget);
      expect(find.text('Sticky Submit Action Bar'), findsOneWidget);
    });
  });
}
