import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/features/users/users_directory_screen.dart';
import 'package:albar_mobile/features/users/users_screen.dart';
import 'package:albar_mobile/features/users/widgets/operator_quick_actions_bottom_sheet.dart';
import 'package:albar_mobile/core/widgets/global_confirmation_bottom_sheet.dart';

void main() {
  Widget buildTestWidget() {
    return const ProviderScope(
      child: MaterialApp(
        home: UsersDirectoryScreen(),
      ),
    );
  }

  testWidgets('UsersDirectoryScreen renders Header, Telemetry Strip, Filter Pills, and Stitch Cards',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Verify Sticky Glassmorphic Top App Bar
    expect(find.text('Alum Pro'), findsOneWidget);
    expect(find.text('Plant 04 · Riyadh Industrial'), findsNothing);

    // Verify Access & Governance Command Bar
    expect(find.text('ACCESS & GOVERNANCE'), findsOneWidget);
    expect(find.text('User Directory'), findsOneWidget);
    expect(find.text('Invite'), findsOneWidget);

    // Verify 3-Column Telemetry Metric Strip
    expect(find.text('TOTAL TEAM'), findsOneWidget);
    expect(find.text('48'), findsWidgets);
    expect(find.text('users'), findsOneWidget);

    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('on-shift'), findsOneWidget);

    expect(find.text('INACTIVE'), findsOneWidget);
    expect(find.text('06'), findsOneWidget);
    expect(find.text('idle/off'), findsOneWidget);

    // Verify Search hint
    expect(find.text('Filter by name, badge ID, line, or role...'), findsOneWidget);

    // Verify Horizontal Filter Pills Track
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Supervisors'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Operators'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Quality QA'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Admins'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);

    // Verify Primary Cards from Stitch
    expect(find.text('Eng. Tariq Al-Hassan'), findsOneWidget);
    expect(find.text('Plant Shift Lead / Supervisor'), findsOneWidget);
    expect(find.text('#SP-1102'), findsOneWidget);
    expect(find.text('Shift A (06:00 - 14:00)'), findsWidgets);
    expect(find.text('ACTIVE TELEMETRY'), findsWidgets);
    expect(find.text('Perms'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    // Scroll to see subsequent cards
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await tester.pumpAndSettle();

    expect(find.text('Sarah Al-Khatib'), findsOneWidget);
    expect(find.text('Head of Industrial QA'), findsOneWidget);
    expect(find.text('#QA-8840'), findsOneWidget);
    expect(find.text('Active 4m ago · Lab Batch #78'), findsOneWidget);
    expect(find.text('AUDITOR TIER 1'), findsOneWidget);
    expect(find.text('Audit Logs'), findsOneWidget);

    // Scroll further down
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -320));
    await tester.pumpAndSettle();

    expect(find.text('Mahmoud Zaidan'), findsOneWidget);
    expect(find.text('Senior Press Operator'), findsOneWidget);
    expect(find.text('#OP-4902'), findsOneWidget);
    expect(find.text('OPERATING'), findsWidgets);
    expect(find.text('Terminal Ping'), findsOneWidget);
  });

  testWidgets('Category pill filter toggles roster correctly', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap Supervisors pill
    await tester.tap(find.text('Supervisors'));
    await tester.pumpAndSettle();

    // Eng. Tariq Al-Hassan (Supervisor) should be visible
    expect(find.text('Eng. Tariq Al-Hassan'), findsOneWidget);

    // Operator Mahmoud Zaidan should not be in the list
    expect(find.text('Mahmoud Zaidan'), findsNothing);

    // Tap Operators pill (fully on-screen at index 2)
    await tester.tap(find.text('Operators'));
    await tester.pumpAndSettle();

    // Mahmoud Zaidan (Operator) should be visible
    expect(find.text('Mahmoud Zaidan'), findsOneWidget);
    expect(find.text('Senior Press Operator'), findsOneWidget);
    expect(find.text('Terminal Ping'), findsOneWidget);

    // Supervisor should not be in the Operator list
    expect(find.text('Eng. Tariq Al-Hassan'), findsNothing);

    // Tap All pill to restore full roster
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Eng. Tariq Al-Hassan'), findsOneWidget);
    expect(find.text('Mahmoud Zaidan'), findsOneWidget);
  });

  testWidgets('Search query filters cards and clear button resets query', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField).first;

    // Search by badge ID
    await tester.enterText(searchField, 'OP-4902');
    await tester.pumpAndSettle();

    // Only Mahmoud Zaidan with badge #OP-4902 should be displayed
    expect(find.text('Mahmoud Zaidan'), findsOneWidget);
    expect(find.text('Eng. Tariq Al-Hassan'), findsNothing);

    // Tap clear button
    await tester.tap(find.byIcon(Icons.cancel));
    await tester.pumpAndSettle();

    // Both cards should be available again
    expect(find.text('Eng. Tariq Al-Hassan'), findsOneWidget);
  });

  testWidgets('Non-existent query displays empty state and Clear Filters button restores list',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField).first;

    await tester.enterText(searchField, 'NonExistentWorkerXYZ');
    await tester.pumpAndSettle();

    // Empty state should be visible
    expect(find.text('No users match criteria'), findsOneWidget);
    expect(find.text('Double check badge IDs, spelling, or switch the filter category pill above.'),
        findsOneWidget);
    expect(find.text('Clear Filters'), findsOneWidget);

    // Tap Clear Filters
    await tester.tap(find.text('Clear Filters'));
    await tester.pumpAndSettle();

    // Cards should return
    expect(find.text('Eng. Tariq Al-Hassan'), findsOneWidget);
  });

  testWidgets('Tapping 3-dot overflow opens Operator Quick Actions and issues Reset OTP toast',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap more_vert on Eng. Tariq Al-Hassan
    final moreButtons = find.byIcon(Icons.more_vert);
    expect(moreButtons, findsWidgets);
    await tester.tap(moreButtons.first);
    await tester.pumpAndSettle();

    // Modal sheet should open
    expect(find.byType(OperatorQuickActionsBottomSheet), findsOneWidget);
    expect(find.text('OPERATOR QUICK ACTIONS'), findsOneWidget);
    expect(find.text('Issue Password Reset OTP'), findsOneWidget);
    expect(find.text('Assign Department Role'), findsOneWidget);
    expect(find.text('Suspend Plant Credentials'), findsOneWidget);

    // Tap Issue Password Reset OTP
    await tester.tap(find.text('Issue Password Reset OTP'));
    await tester.pumpAndSettle();

    // Modal closes and floating toast appears
    expect(find.byType(OperatorQuickActionsBottomSheet), findsNothing);
    expect(find.text('Reset Password applied to Eng. Tariq Al-Hassan'), findsOneWidget);

    // Drain toast auto-dismiss timer
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Suspending credentials prompts Global Confirmation Sheet and updates user status',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Tap more_vert on first user card
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();

    // Tap Suspend Plant Credentials
    await tester.tap(find.text('Suspend Plant Credentials'));
    await tester.pumpAndSettle();

    // Global Confirmation Bottom Sheet opens
    expect(find.byType(GlobalConfirmationBottomSheet), findsOneWidget);
    expect(find.text('AUDIT #SEC-LOCKOUT'), findsOneWidget);
    expect(find.text('Suspend Credentials'), findsOneWidget);

    // Tap Suspend Credentials to confirm
    await tester.tap(find.text('Suspend Credentials'));
    await tester.pumpAndSettle();

    // Confirmation sheet closes, user becomes suspended, and toast appears
    expect(find.byType(GlobalConfirmationBottomSheet), findsNothing);
    expect(find.text('Deactivate applied to Eng. Tariq Al-Hassan'), findsOneWidget);

    // Drain toast auto-dismiss timer
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('UsersScreen alias directly displays UsersDirectoryScreen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: UsersScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('User Directory'), findsOneWidget);
    expect(find.text('Alum Pro'), findsOneWidget);
  });
}
