import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/core/network/api_client.dart';
import 'package:albar_mobile/core/localization/locale_provider.dart';
import 'package:albar_mobile/features/inventory/presentation/screens/new_item_screen.dart';
import 'package:albar_mobile/features/inventory/data/models/item_model.dart';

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

class MockLocaleNotifier extends LocaleNotifier {
  final Locale _initialLocale;
  MockLocaleNotifier(this._initialLocale);

  @override
  Locale build() => _initialLocale;
}

Widget createNewItemTestWidget({ItemModel? item, Locale locale = const Locale('en')}) {
  return ProviderScope(
    overrides: [
      secureStorageProvider.overrideWithValue(MockSecureStorage()),
      localeProvider.overrideWith(() => MockLocaleNotifier(locale)),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('he'),
      ],
      home: NewItemScreen(item: item),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NewItemScreen (Stitch Precision Slate Specification Tests)', () {
    testWidgets('Renders AppBar, SKU-AUTO chip, and core section titles', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createNewItemTestWidget());
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Add New Inventory Item'), findsOneWidget);
      expect(find.text('SKU-AUTO'), findsOneWidget);
      expect(find.text('Profile specs, extrusion metrics & catalog codes'), findsOneWidget);

      // Verify Section 1: CAD
      expect(find.text('DIE CROSS-SECTION / CAD PHOTO'), findsOneWidget);
      expect(find.text('Upload Extrusion Die / Cross-Section'), findsOneWidget);
      expect(find.text('Load Die #AL-7000 Sample'), findsOneWidget);

      // Verify Section 2: Trilingual Names
      expect(find.text('TRILINGUAL PROFILE DESIGNATIONS'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('AR'), findsOneWidget);
      expect(find.text('HE'), findsOneWidget);

      // Verify Section 3: Taxonomy
      expect(find.text('TAXONOMY & CLASSIFICATION MATRIX'), findsOneWidget);
      expect(find.text('System / Series Family'), findsOneWidget);
      expect(find.text('Storage Bay / Warehouse Location'), findsOneWidget);

      // Verify Section 5: Metrics & Sticky Footer
      expect(find.text('PHYSICAL METRICS & STOCK CONTROLS'), findsOneWidget);
      expect(find.text('Save Item'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('Dynamic real-time calculations update when adjusting quantity via touch steppers', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createNewItemTestWidget());
      await tester.pumpAndSettle();

      // Initial defaults: qty=120, length=6.00, weight=1.450
      // 120 * 6 = 720.0 m, 720 * 1.45 = 1,044.0 kg
      expect(find.textContaining('720.0 m'), findsOneWidget);
      expect(find.textContaining('1,044.0 kg'), findsOneWidget);

      // Scroll until stepper is visible
      final addStepper = find.widgetWithIcon(InkWell, Icons.add);
      await tester.ensureVisible(addStepper);
      await tester.pumpAndSettle();

      await tester.tap(addStepper);
      await tester.pumpAndSettle();

      // Quantity should now be 121: 121 * 6 = 726.0 m, 726 * 1.45 = 1,052.7 kg
      expect(find.textContaining('726.0 m'), findsOneWidget);
      expect(find.textContaining('1,052.7 kg'), findsOneWidget);

      // Tap - stepper button
      final removeStepper = find.widgetWithIcon(InkWell, Icons.remove);
      await tester.tap(removeStepper);
      await tester.pumpAndSettle();

      // Should return to 120
      expect(find.textContaining('720.0 m'), findsOneWidget);
      expect(find.textContaining('1,044.0 kg'), findsOneWidget);
    });

    testWidgets('Tapping Load Die #AL-7000 Sample renders CAD visualizer and controls', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createNewItemTestWidget());
      await tester.pumpAndSettle();

      // Tap sample button
      final sampleButton = find.text('Load Die #AL-7000 Sample');
      await tester.tap(sampleButton);
      await tester.pumpAndSettle();

      // Dropzone empty state should be replaced with CAD visualizer & overlay buttons
      expect(find.byTooltip('Replace'), findsOneWidget);
      expect(find.byTooltip('Remove'), findsOneWidget);

      // Tapping Remove clears the sample
      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();

      expect(find.text('Upload Extrusion Die / Cross-Section'), findsOneWidget);
    });

    testWidgets('Validation error banner triggers when all names are empty', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createNewItemTestWidget());
      await tester.pumpAndSettle();

      // Tap Save Item with no names entered
      final saveButton = find.text('Save Item');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Error banner should be visible
      expect(
        find.text('At least one profile designation (English, Arabic, or Hebrew) is mandatory.'),
        findsOneWidget,
      );
    });

    testWidgets('Intercepts back navigation when form is dirty and shows discard confirmation dialog', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(createNewItemTestWidget());
      await tester.pumpAndSettle();

      // Type an English name to make form dirty
      final enInput = find.byType(TextFormField).first;
      await tester.enterText(enInput, 'Curtain Wall Heavy Profile 9000');
      await tester.pumpAndSettle();

      // Tap Back button in AppBar
      final backButton = find.byTooltip('Back');
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      // Confirmation dialog should be displayed
      expect(find.text('Discard Unsaved Item?'), findsOneWidget);
      expect(find.text('Keep Editing'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);

      // Tap Keep Editing
      await tester.tap(find.text('Keep Editing'));
      await tester.pumpAndSettle();

      // Dialog dismissed, still on screen
      expect(find.text('Add New Inventory Item'), findsOneWidget);
    });

    testWidgets('Edit mode renders existing item code and pre-filled fields', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final existingItem = ItemModel(
        id: 'item-edit-999',
        code: 'KLIL-7011-SPEC',
        nameEn: 'Sliding Sash 7000 Special',
        nameAr: 'بروفيل ضلفة 7000 خاص',
        nameHe: 'פרופיל כנף 7000 מיוחד',
        quantity: 250.0,
        height: 6.5,
        metricWeight: 1.82,
        lowStockThreshold: 40.0,
      );

      await tester.pumpWidget(createNewItemTestWidget(item: existingItem));
      await tester.pumpAndSettle();

      expect(find.text('Edit Inventory Item'), findsOneWidget);
      expect(find.text('KLIL-7011-SPEC'), findsNWidgets(2));
      expect(find.text('Update Item'), findsOneWidget);
    });
  });
}
