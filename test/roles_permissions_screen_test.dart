import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/features/roles/roles_permissions_screen.dart';
import 'package:albar_mobile/features/roles/presentation/widgets/roles_header.dart';
import 'package:albar_mobile/features/roles/presentation/widgets/roles_telemetry_kpi.dart';
import 'package:albar_mobile/features/roles/presentation/widgets/zero_trust_banner.dart';

void main() {
  Widget buildTestWidget() {
    return const ProviderScope(
      child: MaterialApp(
        home: RolesPermissionsScreen(),
      ),
    );
  }

  testWidgets('RolesPermissionsScreen renders Top App Bar, Telemetry KPI Trio, Header and Stitch Cards',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 884));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Verify Sticky Top Header
    expect(find.byType(RolesHeader), findsOneWidget);
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

    // Verify Title & Action Bar
    expect(find.text('ACCESS MATRIX · IAM v2.4'), findsOneWidget);
    expect(find.text('Roles & Security Policies'), findsOneWidget);
    expect(find.text('New Role'), findsOneWidget);
    expect(find.byKey(const Key('btn-new-role')), findsOneWidget);

    // Verify Telemetry KPI Trio
    expect(find.byType(RolesTelemetryKpi), findsOneWidget);
    expect(find.text('DEFINED'), findsOneWidget);
    expect(find.text('6'), findsWidgets); // 6 Defined roles KPI + 6 members for QC
    expect(find.text('Roles'), findsOneWidget);

    expect(find.text('ASSIGNED'), findsOneWidget);
    expect(find.text('48'), findsOneWidget);
    expect(find.text('Users'), findsOneWidget);

    expect(find.text('VIOLATIONS'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    // Verify Section Header & Count Badge
    expect(find.text('Configured Access Profiles'), findsOneWidget);
    expect(find.text('5 active'), findsOneWidget);
    expect(find.text('EXPAND ALL'), findsOneWidget);

    // Verify the 5 primary configured roles from Stitch
    expect(find.text('Plant Supervisor'), findsOneWidget);
    expect(find.text('Press Operator'), findsOneWidget);
    expect(find.text('Quality Control Lead'), findsOneWidget);
    expect(find.text('Commercial & Dispatch'), findsOneWidget);
    expect(find.text('Super Administrator'), findsOneWidget);

    // Verify Zero Trust Banner
    expect(find.byType(ZeroTrustBanner), findsOneWidget);
    expect(find.text('Zero Trust Policy Active'), findsOneWidget);
  });

  testWidgets('Individual RoleCard expands smoothly on tap and reveals authorizations & capability matrix',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Granted authorizations should not be visible initially
    expect(find.text('Live telemetry override & calibration bypass'), findsNothing);

    // Tap the Plant Supervisor card header to expand
    await tester.tap(find.text('Plant Supervisor'));
    await tester.pumpAndSettle();

    // Verify granted authorizations are now visible
    expect(find.text('GRANTED AUTHORIZATIONS'), findsOneWidget);
    expect(find.text('Live telemetry override & calibration bypass'), findsOneWidget);
    expect(find.text('SCADA primary extrusion press sequencing'), findsOneWidget);
    expect(find.text('Shift handover inspection final sign-off'), findsOneWidget);
    expect(find.text('Urgent raw billet PO auto-drafting'), findsOneWidget);

    // Verify module capabilities grid
    expect(find.text('MODULE CAPABILITIES'), findsOneWidget);
    expect(find.text('READ'), findsOneWidget);
    expect(find.text('WRITE'), findsOneWidget);
    expect(find.text('APPROVE'), findsOneWidget);
    expect(find.text('ADMIN'), findsOneWidget);
    expect(find.text('UNRESTRICTED'), findsOneWidget);
    expect(find.text('LINE OVERRIDE'), findsOneWidget);
    expect(find.text('FLOOR LEVEL'), findsOneWidget);

    // Verify audit note and View Assignees button
    expect(find.text('Last policy audit: 3 days ago'), findsOneWidget);
    expect(find.text('View 8 Assignees'), findsOneWidget);

    // Tapping again collapses the card
    await tester.tap(find.text('Plant Supervisor'));
    await tester.pumpAndSettle();
    expect(find.text('Live telemetry override & calibration bypass'), findsNothing);
  });

  testWidgets('Capability pill toggling changes status between active/granted and revoked with micro-interaction',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1200));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Expand Plant Supervisor
    await tester.tap(find.text('Plant Supervisor'));
    await tester.pumpAndSettle();

    // Initially READ capability is UNRESTRICTED
    expect(find.text('UNRESTRICTED'), findsOneWidget);

    // Tap the READ capability pill
    await tester.tap(find.text('UNRESTRICTED'));
    await tester.pumpAndSettle();

    // Now it should be REVOKED
    expect(find.text('REVOKED'), findsOneWidget);

    // Tap it again to toggle back
    await tester.tap(find.text('REVOKED'));
    await tester.pumpAndSettle();

    // Now it should be ACTIVE
    expect(find.text('ACTIVE'), findsOneWidget);
  });

  testWidgets('Expand All and Collapse All toggles all 5 role cards in unison',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 2000));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('EXPAND ALL'), findsOneWidget);
    expect(find.text('GRANTED AUTHORIZATIONS'), findsNothing);

    // Tap EXPAND ALL
    await tester.tap(find.byKey(const Key('toggle-all-btn')));
    await tester.pumpAndSettle();

    expect(find.text('COLLAPSE ALL'), findsOneWidget);
    expect(find.text('GRANTED AUTHORIZATIONS'), findsNWidgets(5));

    // Tap COLLAPSE ALL
    await tester.tap(find.byKey(const Key('toggle-all-btn')));
    await tester.pumpAndSettle();

    expect(find.text('EXPAND ALL'), findsOneWidget);
    expect(find.text('GRANTED AUTHORIZATIONS'), findsNothing);
  });

  testWidgets('Search input filters role roster dynamically and clear button resets filter',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('5 active'), findsOneWidget);

    // Enter search keyword 'scada'
    await tester.enterText(find.byKey(const Key('role-search-input')), 'scada');
    await tester.pumpAndSettle();

    // Should only match Plant Supervisor
    expect(find.text('Plant Supervisor'), findsOneWidget);
    expect(find.text('Press Operator'), findsNothing);
    expect(find.text('Quality Control Lead'), findsNothing);
    expect(find.text('Commercial & Dispatch'), findsNothing);
    expect(find.text('Super Administrator'), findsNothing);
    expect(find.text('1 active'), findsOneWidget);

    // Cancel icon should appear
    expect(find.byKey(const Key('clear-search')), findsOneWidget);

    // Tap cancel icon to clear search
    await tester.tap(find.byKey(const Key('clear-search')));
    await tester.pumpAndSettle();

    // All 5 roles restored
    expect(find.text('5 active'), findsOneWidget);
    expect(find.text('Plant Supervisor'), findsOneWidget);
    expect(find.text('Press Operator'), findsOneWidget);
  });

  testWidgets('Empty state appears when no security profiles match search and Clear button restores list',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Enter non-matching query
    await tester.enterText(find.byKey(const Key('role-search-input')), 'xyz_nonexistent_token');
    await tester.pumpAndSettle();

    // Empty state should be visible
    expect(find.text('No Security Profiles Match'), findsOneWidget);
    expect(find.text('CLEAR SEARCH FILTER'), findsOneWidget);
    expect(find.text('0 active'), findsOneWidget);

    // Tap CLEAR SEARCH FILTER
    await tester.tap(find.text('CLEAR SEARCH FILTER'));
    await tester.pumpAndSettle();

    expect(find.text('No Security Profiles Match'), findsNothing);
    expect(find.text('5 active'), findsOneWidget);
    expect(find.text('Plant Supervisor'), findsOneWidget);
  });

  testWidgets('Define New Role modal creates and deploys new security policy',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1000));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap New Role button
    await tester.tap(find.byKey(const Key('btn-new-role')));
    await tester.pumpAndSettle();

    // Verify modal elements
    expect(find.text('SECURITY PROVISIONING'), findsOneWidget);
    expect(find.text('Define New Role'), findsOneWidget);
    expect(find.text('ROLE NAME'), findsOneWidget);
    expect(find.text('DEPARTMENT / MODULE'), findsOneWidget);
    expect(find.text('Deploy Policy'), findsOneWidget);

    // Enter new role name
    await tester.enterText(find.widgetWithText(TextField, 'e.g. Anodizing Plant Technician'), 'Anodizing Plant Technician');
    await tester.pumpAndSettle();

    // Tap Deploy Policy
    await tester.tap(find.text('Deploy Policy'));
    await tester.pump(const Duration(milliseconds: 200));

    // Verify transient Enforcing state
    expect(find.text('Enforcing...'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(milliseconds: 700));

    // Modal dismissed, new role appears at the top
    expect(find.text('Anodizing Plant Technician'), findsOneWidget);
    expect(find.text('6 active'), findsOneWidget);
  });
}
