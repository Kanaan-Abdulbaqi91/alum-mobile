import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/features/auth/login_screen.dart';
import 'package:albar_mobile/core/network/api_client.dart';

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

Widget createTestWidget() {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
    ],
    child: const MaterialApp(
      locale: Locale('en'),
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
      home: LoginScreen(),
    ),
  );
}

void main() {
  testWidgets('LoginScreen renders all Stitch components, monogram, fields, and quick roles', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Telemetry and Brand Header
    expect(find.text('PLANT 04 · RIYADH ONLINE'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Alum Pro v4.2'), findsOneWidget);

    // 2. Language Switcher
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('עברית'), findsOneWidget);

    // 3. Form elements
    expect(find.text('CORPORATE EMAIL'), findsOneWidget);
    expect(find.text('PASSWORD'), findsOneWidget);
    expect(find.text('Forgot?'), findsOneWidget);
    expect(find.text('Remember this device'), findsOneWidget);
    expect(find.text('TLS 1.3'), findsOneWidget);

    // 4. Action buttons
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Use Biometrics (FaceID / Fingerprint)'), findsOneWidget);
    expect(find.text('Corporate Single Sign-On (SSO)'), findsOneWidget);

    // 5. Quick Switch Test Roles
    expect(find.text('QUICK SWITCH TEST ROLES:'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Procurement'), findsOneWidget);
    expect(find.text('Plant QC'), findsOneWidget);

    // 6. Security Footer
    expect(find.text('Protected by 256-bit TLS encryption • Alum Pro v4.2'), findsOneWidget);

    // 7. Test Quick Switch role click
    await tester.tap(find.text('Admin'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('admin@albar.test'), findsOneWidget);

    await tester.tap(find.text('Procurement'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('rami@marda.com'), findsOneWidget);

    await tester.tap(find.text('Plant QC'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('bahaa@marda.com'), findsOneWidget);
  });

  testWidgets('Client-side email validation warns on invalid format', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap sign in with empty fields
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Corporate email is required'), findsOneWidget);

    // Enter invalid email
    final emailField = find.byType(TextField).first;
    await tester.enterText(emailField, 'not-an-email');
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Enter a valid corporate email'), findsOneWidget);
  });
}
