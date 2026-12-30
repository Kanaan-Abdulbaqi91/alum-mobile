import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/features/notifications/notifications_screen.dart';

Widget createNotificationsTestWidget() {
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
      home: NotificationsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NotificationsScreen Widget Tests (Stitch 1a5a1581925c4edc998d63050158c751)', () {
    testWidgets('Renders all Stitch Precision Slate components & notification feed',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2604);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNotificationsTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 1. Top Glassmorphic App Bar (Unified AlbarAppBar with Localization shown always)
      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('Alerts'), findsWidgets);
      expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);
      expect(find.byIcon(Icons.translate), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);

      // 2. Audit & Logs Header Row + CTA
      expect(find.text('AUDIT & LOGS'), findsOneWidget);
      expect(find.text('Notifications'), findsWidgets);
      expect(find.text('Mark All Read'), findsOneWidget);

      // 3. Live Telemetry Status Bar
      expect(find.text('Active Feed:'), findsOneWidget);
      expect(find.text('4 Unresolved'), findsOneWidget);
      expect(find.text('Telemetry Live'), findsOneWidget);

      // 4. Horizontally Scrollable Segmented Filter Pills
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Production'), findsOneWidget);
      expect(find.text('Commercial'), findsOneWidget);
      expect(find.text('Security & IAM'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);

      // 5. Section "TODAY · 18 May 2026"
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('18 May 2026'), findsOneWidget);

      // Card 1: Critical Production Alert
      expect(find.text('Critical Production Alert'), findsOneWidget);
      expect(find.text('Press Line 02 • Cavitation'), findsOneWidget);
      expect(find.text('View Line Telemetry'), findsOneWidget);
      expect(find.text('LOG_ID: #40921'), findsOneWidget);

      // Card 2: Commercial Hold
      expect(find.text('Commercial Hold'), findsOneWidget);
      expect(find.text('SO-2026-1049 • Credit Cap'), findsOneWidget);
      expect(find.text('Review SO'), findsOneWidget);
      expect(find.text('FIN_AUTH: PENDING'), findsOneWidget);

      // Card 3: Inventory Alert
      expect(find.text('Inventory Alert'), findsOneWidget);
      expect(find.text('Raw Materials • Reorder Trigger'), findsOneWidget);
      expect(find.text('Trigger PR'), findsOneWidget);
      expect(find.text('SKU: TB-PL-24'), findsOneWidget);

      // Card 4: Quality Clearance
      expect(find.text('Quality Clearance'), findsOneWidget);
      expect(find.text('Batch #B-8841 Passed'), findsOneWidget);
      expect(find.text('QA Certified Spec ISO-9001'), findsOneWidget);
      expect(find.text('PASS 100%'), findsOneWidget);

      // 6. Section "YESTERDAY · 17 May 2026"
      expect(find.text('YESTERDAY'), findsOneWidget);
      expect(find.text('17 May 2026'), findsOneWidget);

      // Card 5: Security Alert
      expect(find.text('Security Alert'), findsOneWidget);
      expect(find.text('IAM Anomaly Challenge'), findsOneWidget);
      expect(find.text('IP: 10.14.99.112'), findsOneWidget);
      expect(find.text('Resolved via MFA'), findsOneWidget);

      // Card 6: System Backup
      expect(find.text('System Backup'), findsOneWidget);
      expect(find.text('DB Cluster Maintenance'), findsOneWidget);
      expect(find.text('HASH: e89f...21a'), findsOneWidget);
      expect(find.text('Replica In Sync'), findsOneWidget);


      // Unmount to dispose timers
      await tester.pumpWidget(Container());
      await tester.pump();
    });

    testWidgets('Tapping Mark All Read triggers optimistic UI updates',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2604);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNotificationsTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('4 Unresolved'), findsOneWidget);
      expect(find.text('Mark All Read'), findsOneWidget);

      // Tap Mark All Read button
      await tester.tap(find.text('Mark All Read'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Badge transitions to 0 Unresolved
      expect(find.text('0 Unresolved'), findsOneWidget);

      // Button transitions to Completed
      expect(find.text('Completed'), findsOneWidget);

      // Unmount to dispose timers
      await tester.pumpWidget(Container());
      await tester.pump();
    });

    testWidgets('Filter selection and empty state reset workflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2604);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createNotificationsTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap Commercial filter tab
      await tester.tap(find.text('Commercial'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Commercial cards visible
      expect(find.text('Commercial Hold'), findsOneWidget);
      expect(find.text('Critical Production Alert'), findsNothing);

      // Open search and enter query that matches nothing
      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      await tester.enterText(find.byType(TextField), 'NonExistentLogQuery999');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Empty state visible
      expect(find.text('No logs in this category'), findsOneWidget);
      expect(
        find.text(
          'All telemetry pipelines are green. Filter options can be reset to show all events.',
        ),
        findsOneWidget,
      );
      expect(find.text('View All Notifications'), findsOneWidget);

      // Tap reset CTA
      await tester.tap(find.text('View All Notifications'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Resets back to All
      expect(find.text('No logs in this category'), findsNothing);
      expect(find.text('Critical Production Alert'), findsOneWidget);

      // Unmount to dispose timers
      await tester.pumpWidget(Container());
      await tester.pump();
    });
  });
}
