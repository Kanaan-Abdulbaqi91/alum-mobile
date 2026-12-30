import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:albar_mobile/core/auth/auth_provider.dart';
import 'package:albar_mobile/core/network/api_client.dart';
import 'package:albar_mobile/data/models/user.dart';
import 'package:albar_mobile/features/settings/data/local_settings_repository.dart';
import 'package:albar_mobile/features/settings/models/settings_draft.dart';
import 'package:albar_mobile/features/settings/presentation/settings_providers.dart';
import 'package:albar_mobile/features/settings/settings_screen.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';

class MockSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _storage = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _storage[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value != null) {
      _storage[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _storage.remove(key);
  }
}

class FakeLocalSettingsRepository implements LocalSettingsRepository {
  SettingsDraft? draft;

  @override
  Future<SettingsDraft> loadSettings({
    String? tenantName,
    String? tenantSlug,
    String? userName,
    String? userEmail,
  }) async {
    return draft ??
        SettingsDraft.initial(
          tenantName: tenantName,
          tenantSlug: tenantSlug,
          userName: userName,
          userEmail: userEmail,
        );
  }

  @override
  Future<void> saveSettings(SettingsDraft d) async {
    draft = d;
  }

  @override
  Future<void> resetBuffer() async {
    if (draft != null) {
      draft = draft!.copyWith(bufferMb: 0.0, bufferRecords: 0);
    }
  }
}

Widget createSettingsTestWidget({
  User? user,
  LocalSettingsRepository? repository,
}) {
  final testUser = user ??
      const User(
        id: 'usr-admin-01',
        name: 'Marcus Vance',
        email: 'marcus.vance@albar.test',
        role: UserRole.admin,
        tenantId: 'tenant-04',
        tenantSlug: 'albar-prod-8942',
      );

  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
      if (repository != null)
        localSettingsRepositoryProvider.overrideWithValue(repository),
      authProvider.overrideWith(() {
        final notifier = AuthNotifier();
        return notifier;
      }),
    ],
    child: Consumer(
      builder: (context, ref, child) {
        // Set up the user
        Future.microtask(() {
          ref.read(authProvider.notifier).updateUser(testUser);
        });

        return const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [
            Locale('en'),
            Locale('ar'),
            Locale('he'),
          ],
          home: SettingsScreen(),
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SettingsScreen renders header, sync chip, category pills and company tab for admin', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));

    await tester.pumpWidget(createSettingsTestWidget());
    await tester.pumpAndSettle();

    // Verify Title & Top Header
    expect(find.text('Settings & Preferences'), findsOneWidget);
    expect(find.text('WORKSPACE SYNC'), findsOneWidget);

    // Verify Admin Tabs
    expect(find.text('Company'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Security & 2FA'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Machinery'), findsOneWidget);

    // Verify Company Tab Cards
    expect(find.text('Corporate Identity'), findsOneWidget);
    expect(find.text('ENTITY-01'), findsOneWidget);
    expect(find.text('Plant & Dispatch Location'), findsOneWidget);
    expect(find.text('GEO-FENCE ACTIVE'), findsOneWidget);
    expect(find.text('Localization & Precision'), findsOneWidget);
    expect(find.text('Tenant & Compliance'), findsOneWidget);
  });

  testWidgets('SettingsScreen hides Company tab for non-admin user and selects Account by default', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));

    const operatorUser = User(
      id: 'usr-operator-01',
      name: 'Eng. Tariq Al-Hassan',
      email: 'tariq.hassan@albar-systems.com',
      role: UserRole.operation,
      tenantId: 'tenant-04',
      tenantSlug: 'albar-prod-8942',
    );

    await tester.pumpWidget(createSettingsTestWidget(user: operatorUser));
    await tester.pumpAndSettle();

    // Verify Company pill is NOT present
    expect(find.text('Company'), findsNothing);

    // Other tabs are present
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Security & 2FA'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);
    expect(find.text('Machinery'), findsOneWidget);

    // Profile card on Account tab is visible
    expect(find.text('Lead Shift Supervisor · Plant 04 Riyadh Industrial'), findsOneWidget);
    expect(find.text('Auth Level 4'), findsOneWidget);
    expect(find.text('4. System & Localization'), findsOneWidget);
    expect(find.textContaining('Log Out Shift'), findsOneWidget);
  });

  testWidgets('Switching to Alerts tab shows toggles and updates active count badge', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));

    await tester.pumpWidget(createSettingsTestWidget());
    await tester.pumpAndSettle();

    // Tap on Alerts pill
    await tester.ensureVisible(find.text('Alerts'));
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();

    expect(find.text('2. Notifications & Shift Alerts'), findsOneWidget);
    expect(find.text('3 Active'), findsOneWidget);
    expect(find.text('Critical Plant Alarm Push'), findsOneWidget);
    expect(find.text('Audio Haptic Tone for Stock Breach'), findsOneWidget);
    expect(find.text('Scheduled Maintenance Reminders'), findsOneWidget);

    // Toggle one switch off
    final switches = find.byType(Switch);
    expect(switches, findsNWidgets(3));

    await tester.tap(switches.first);
    await tester.pumpAndSettle();

    // Badge updates to 2 Active
    expect(find.text('2 Active'), findsOneWidget);

    // Sticky save bar should now appear because form is dirty
    expect(find.text('Discard'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets('Switching to Machinery tab shows facility node controls and Force Sync button', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));

    await tester.pumpWidget(createSettingsTestWidget());
    await tester.pumpAndSettle();

    // Tap on Machinery pill
    await tester.ensureVisible(find.text('Machinery'));
    await tester.tap(find.text('Machinery'));
    await tester.pumpAndSettle();

    expect(find.text('1. Facility & Operational Node'), findsOneWidget);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('PRIMARY PLANT NODE'), findsOneWidget);
    expect(find.text('TELEMETRY SYNC FREQUENCY'), findsOneWidget);
    expect(find.text('OFFLINE STORAGE BUFFER'), findsOneWidget);
    expect(find.text('Force Sync'), findsOneWidget);
  });

  testWidgets('Switching to Security tab displays biometrics, 2FA and change password form', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 900));

    await tester.pumpWidget(createSettingsTestWidget());
    await tester.pumpAndSettle();

    // Tap on Security & 2FA pill
    await tester.ensureVisible(find.text('Security & 2FA'));
    await tester.tap(find.text('Security & 2FA'));
    await tester.pumpAndSettle();

    expect(find.text('3. Security & Access'), findsOneWidget);
    expect(find.text('Compliance Validated'), findsOneWidget);
    expect(find.text('Hardware Biometrics'), findsOneWidget);
    expect(find.text('Two-Factor Authentication'), findsOneWidget);
    expect(find.text('Active Sessions'), findsOneWidget);
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Update Password'), findsOneWidget);
  });
}
