import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import 'package:albar_mobile/data/models/alert_item.dart';
import 'package:albar_mobile/data/repositories/alert_repository.dart';
import 'package:albar_mobile/features/alerts/alerts_screen.dart';

class _FakeAlertRepository extends AlertRepository {
  final List<AlertItem> items;
  _FakeAlertRepository(this.items) : super(Dio());

  @override
  Future<List<AlertItem>> getAlerts({
    int page = 1,
    int limit = 50,
    String? severity,
    String? locationId,
    String? query,
  }) async =>
      items;
}

final List<AlertItem> _seededAlerts = [
  AlertItem.fromJson({
    'id': 'item-crit-1',
    'code': 'KL-7000-SASH',
    'name_en': 'Sliding Sash Profile 7000',
    'name_ar': 'بروفيل سحاب 7000',
    'quantity': 0,
    'reserved_quantity': 0,
    'low_stock_threshold': 50,
    'metric_weight': 1.45,
    'location_name': 'Bay A-12',
    'system_name': 'Klil 7000',
    'group_name': 'Profiles',
  }),
  AlertItem.fromJson({
    'id': 'item-warn-1',
    'code': 'THB-8820',
    'name_en': 'Thermal Break Strip PA66',
    'name_ar': 'شريط عزل حراري',
    'quantity': 35,
    'reserved_quantity': 5,
    'low_stock_threshold': 60,
    'metric_weight': 0.35,
    'location_name': 'Bay C-04',
    'system_name': 'Thermal',
    'group_name': 'Hardware',
  }),
];

Widget createAlertsTestWidget({List<AlertItem>? alerts}) {
  return ProviderScope(
    overrides: [
      alertRepositoryProvider.overrideWithValue(_FakeAlertRepository(alerts ?? _seededAlerts)),
    ],
    child: const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [Locale('en'), Locale('ar'), Locale('he')],
      home: AlertsScreen(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AlertsScreen Live Low-Stock Widget Tests', () {
    testWidgets('Renders live low-stock alerts with critical & warning counts', (tester) async {
      tester.view.physicalSize = const Size(780, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createAlertsTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Alum Pro'), findsOneWidget);
      expect(find.text('Sliding Sash Profile 7000'), findsOneWidget);
      expect(find.text('Thermal Break Strip PA66'), findsOneWidget);
      expect(find.text('KL-7000-SASH'), findsOneWidget);
      expect(find.text('THB-8820'), findsOneWidget);
    });

    testWidgets('Filtering by Critical hides non-critical warning items', (tester) async {
      tester.view.physicalSize = const Size(780, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createAlertsTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final critFilter = find.textContaining('Critical').first;
      await tester.tap(critFilter);
      await tester.pumpAndSettle();

      expect(find.text('Sliding Sash Profile 7000'), findsOneWidget);
      expect(find.text('Thermal Break Strip PA66'), findsNothing);
    });

    testWidgets('Empty alerts list renders clean all-clear state', (tester) async {
      tester.view.physicalSize = const Size(780, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(createAlertsTestWidget(alerts: const []));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Sliding Sash Profile 7000'), findsNothing);
    });
  });
}
