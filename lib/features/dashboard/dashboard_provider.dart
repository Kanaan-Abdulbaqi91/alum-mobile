import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/alert_item.dart';
import '../../data/models/purchase_order.dart';
import '../../data/models/sales_order.dart';
import '../../data/repositories/analytics_repository.dart';
import '../../data/repositories/alert_repository.dart';
import '../../data/repositories/sales_order_repository.dart';
import '../../data/repositories/purchase_order_repository.dart';
import '../../data/repositories/notification_repository.dart';

enum OrderType { sales, purchase }

enum UnifiedOrderStatus { completed, inTransit, processing, pending }

class DashboardOrderItem {
  final String id;
  final String orderNumber;
  final OrderType type;
  final String partyName;
  final String partySubtitle;
  final double amount;
  final UnifiedOrderStatus status;
  final String statusLabel;
  final DateTime date;
  final SalesOrder? salesOrder;
  final PurchaseOrder? purchaseOrder;

  const DashboardOrderItem({
    required this.id,
    required this.orderNumber,
    required this.type,
    required this.partyName,
    required this.partySubtitle,
    required this.amount,
    required this.status,
    required this.statusLabel,
    required this.date,
    this.salesOrder,
    this.purchaseOrder,
  });

  bool get isSales => type == OrderType.sales;
  bool get isPurchase => type == OrderType.purchase;
}

class DashboardState {
  final bool isLoading;
  final bool isRefreshing;
  final DateTime lastSyncTime;
  final int totalUniqueItems;
  final int totalStock;
  final int lowStockItems;
  final int totalSystems;
  final double fulfillmentRate;
  final double trendPct;
  final List<AlertItem> criticalAlerts;
  final int totalAlertsCount;
  final int criticalAlertsCount;
  final List<DashboardOrderItem> allOrders;
  final int activeFilterIndex; // 0: All, 1: Sales, 2: Purchase, 3: Pending Review
  final StoreStatusData storeStatus;
  final List<RecentActivityItem> recentActivities;
  final String? errorMessage;

  const DashboardState({
    this.isLoading = false,
    this.isRefreshing = false,
    required this.lastSyncTime,
    this.totalUniqueItems = 0,
    this.totalStock = 0,
    this.lowStockItems = 0,
    this.totalSystems = 0,
    this.fulfillmentRate = 0.0,
    this.trendPct = 0.0,
    this.criticalAlerts = const [],
    this.totalAlertsCount = 0,
    this.criticalAlertsCount = 0,
    this.allOrders = const [],
    this.activeFilterIndex = 0,
    this.storeStatus = const StoreStatusData(),
    this.recentActivities = const [],
    this.errorMessage,
  });

  // Filtered orders stream
  List<DashboardOrderItem> get filteredOrders {
    switch (activeFilterIndex) {
      case 1:
        return allOrders.where((o) => o.isSales).toList();
      case 2:
        return allOrders.where((o) => o.isPurchase).toList();
      case 3:
        return allOrders
            .where((o) =>
                o.status == UnifiedOrderStatus.pending ||
                o.status == UnifiedOrderStatus.processing)
            .toList();
      case 0:
      default:
        return allOrders;
    }
  }

  DashboardState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    DateTime? lastSyncTime,
    int? totalUniqueItems,
    int? totalStock,
    int? lowStockItems,
    int? totalSystems,
    double? fulfillmentRate,
    double? trendPct,
    List<AlertItem>? criticalAlerts,
    int? totalAlertsCount,
    int? criticalAlertsCount,
    List<DashboardOrderItem>? allOrders,
    int? activeFilterIndex,
    StoreStatusData? storeStatus,
    List<RecentActivityItem>? recentActivities,
    String? errorMessage,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      totalUniqueItems: totalUniqueItems ?? this.totalUniqueItems,
      totalStock: totalStock ?? this.totalStock,
      lowStockItems: lowStockItems ?? this.lowStockItems,
      totalSystems: totalSystems ?? this.totalSystems,
      fulfillmentRate: fulfillmentRate ?? this.fulfillmentRate,
      trendPct: trendPct ?? this.trendPct,
      criticalAlerts: criticalAlerts ?? this.criticalAlerts,
      totalAlertsCount: totalAlertsCount ?? this.totalAlertsCount,
      criticalAlertsCount: criticalAlertsCount ?? this.criticalAlertsCount,
      allOrders: allOrders ?? this.allOrders,
      activeFilterIndex: activeFilterIndex ?? this.activeFilterIndex,
      storeStatus: storeStatus ?? this.storeStatus,
      recentActivities: recentActivities ?? this.recentActivities,
      errorMessage: errorMessage,
    );
  }
}

final dashboardNotifierProvider =
    NotifierProvider<DashboardNotifier, DashboardState>(() {
  return DashboardNotifier();
});

class DashboardNotifier extends Notifier<DashboardState> {
  AnalyticsRepository get _analyticsRepo => ref.read(analyticsRepositoryProvider);
  AlertRepository get _alertRepo => ref.read(alertRepositoryProvider);
  SalesOrderRepository get _salesOrderRepo => ref.read(salesOrderRepositoryProvider);
  PurchaseOrderRepository get _purchaseOrderRepo =>
      ref.read(purchaseOrderRepositoryProvider);

  Timer? _pollingTimer;
  bool _disposed = false;

  bool get _isTestEnvironment {
    try {
      return WidgetsBinding.instance.runtimeType
          .toString()
          .toLowerCase()
          .contains('test');
    } catch (_) {
      return false;
    }
  }

  @override
  DashboardState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _pollingTimer?.cancel();
      _pollingTimer = null;
    });

    startPolling();

    // Initial parallel fetch
    Future.microtask(() {
      if (!_disposed) {
        loadDashboardData(isInitial: true);
      }
    });

    return DashboardState(
      isLoading: true,
      lastSyncTime: DateTime.now(),
    );
  }

  void startPolling() {
    _pollingTimer?.cancel();
    if (_isTestEnvironment) return;
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_disposed) {
        loadDashboardData(silent: true);
      }
    });
  }

  void pausePolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  void resumePolling() {
    if (_disposed) return;
    loadDashboardData(silent: true);
    startPolling();
  }

  Future<void> loadDashboardData({
    bool isInitial = false,
    bool silent = false,
  }) async {
    if (_disposed) return;
    if (isInitial) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    } else if (!silent) {
      state = state.copyWith(isRefreshing: true, errorMessage: null);
    }

    try {
      // Parallel execution of all 6 live endpoints:
      // 1. GET /api/analytics/summary
      // 2. GET /api/alerts?severity=critical
      // 3. GET /api/sales-orders?limit=5
      // 4. GET /api/purchase-orders?limit=5
      // 5. GET /api/analytics/store-status
      // 6. GET /api/analytics/recent-activity?limit=10
      final results = await Future.wait([
        _fetchSummarySafely(),
        _fetchAlertsSafely(),
        _fetchSalesOrdersSafely(),
        _fetchPurchaseOrdersSafely(),
        _fetchStoreStatusSafely(),
        _fetchRecentActivitySafely(),
      ]);

      if (_disposed) return;

      final summaryMap = results[0] as Map<String, dynamic>;
      final alertsMap = results[1] as Map<String, dynamic>;
      final salesOrders = results[2] as List<SalesOrder>;
      final purchaseOrders = results[3] as List<PurchaseOrder>;
      final storeStatus = results[4] as StoreStatusData;
      final recentActivities = results[5] as List<RecentActivityItem>;

      final unified = _mergeAndSortOrders(salesOrders, purchaseOrders);

      final totalUnique = summaryMap['totalUniqueItems'] is num
          ? (summaryMap['totalUniqueItems'] as num).toInt()
          : (int.tryParse('${summaryMap['totalUniqueItems']}') ?? 0);

      final totalStock = summaryMap['totalStock'] is num
          ? (summaryMap['totalStock'] as num).toInt()
          : (int.tryParse('${summaryMap['totalStock']}') ?? 0);

      final lowStock = summaryMap['lowStockItems'] is num
          ? (summaryMap['lowStockItems'] as num).toInt()
          : (int.tryParse('${summaryMap['lowStockItems']}') ?? 0);

      final totalSystems = summaryMap['totalSystems'] is num
          ? (summaryMap['totalSystems'] as num).toInt()
          : (int.tryParse('${summaryMap['totalSystems']}') ?? 0);

      final fulfillmentRate = summaryMap['fulfillmentRate'] is num
          ? (summaryMap['fulfillmentRate'] as num).toDouble()
          : (totalUnique > 0
              ? (((totalUnique - lowStock).clamp(0, totalUnique) / totalUnique) * 100.0)
              : 0.0);

      final alertsList =
          (alertsMap['alerts'] as List<AlertItem>?) ?? const <AlertItem>[];
      final totalAlerts = (alertsMap['totalCount'] as int?) ?? alertsList.length;
      final criticalAlerts = (alertsMap['criticalCount'] as int?) ??
          alertsList.where((a) => a.severity == AlertSeverity.critical).length;

      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        lastSyncTime: DateTime.now(),
        totalUniqueItems: totalUnique,
        totalStock: totalStock,
        lowStockItems: lowStock,
        totalSystems: totalSystems,
        fulfillmentRate: fulfillmentRate,
        criticalAlerts: alertsList,
        totalAlertsCount: totalAlerts,
        criticalAlertsCount: criticalAlerts,
        allOrders: unified,
        storeStatus: storeStatus,
        recentActivities: recentActivities,
        errorMessage: null,
      );
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        lastSyncTime: DateTime.now(),
        errorMessage: 'Unable to load dashboard data. Pull down to retry.',
      );
    }
  }

  Future<Map<String, dynamic>> _fetchSummarySafely() async {
    try {
      return await _analyticsRepo.getSummary();
    } catch (_) {
      return const {
        'totalUniqueItems': 0,
        'totalStock': 0,
        'lowStockItems': 0,
        'totalSystems': 0,
      };
    }
  }

  Future<Map<String, dynamic>> _fetchAlertsSafely() async {
    try {
      final summary = await _alertRepo.getAlertsSummary();
      final alerts = summary['alerts'] as List<AlertItem>;
      if (alerts.isNotEmpty) {
        return summary;
      }
      final directList = await _alertRepo.getAlerts(limit: 5, severity: 'critical');
      return {
        'alerts': directList,
        'totalCount': directList.length,
        'criticalCount': directList.length,
      };
    } catch (_) {}
    return const {
      'alerts': <AlertItem>[],
      'totalCount': 0,
      'criticalCount': 0,
    };
  }

  Future<List<SalesOrder>> _fetchSalesOrdersSafely() async {
    try {
      return await _salesOrderRepo.getOrders(limit: 5);
    } catch (_) {
      return const [];
    }
  }

  Future<List<PurchaseOrder>> _fetchPurchaseOrdersSafely() async {
    try {
      return await _purchaseOrderRepo.getOrders(limit: 5);
    } catch (_) {
      return const [];
    }
  }

  Future<StoreStatusData> _fetchStoreStatusSafely() async {
    try {
      return await _analyticsRepo.getStoreStatus();
    } catch (_) {
      return const StoreStatusData();
    }
  }

  Future<List<RecentActivityItem>> _fetchRecentActivitySafely() async {
    try {
      final res = await _analyticsRepo.getRecentActivity(limit: 10);
      return res.activities;
    } catch (_) {
      return const [];
    }
  }

  List<DashboardOrderItem> _mergeAndSortOrders(
      List<SalesOrder> sales, List<PurchaseOrder> purchases) {
    final List<DashboardOrderItem> list = [];

    for (final s in sales) {
      final partyName =
          (s.customerName != null && s.customerName!.trim().isNotEmpty)
              ? s.customerName!.trim()
              : 'Customer';
      final partySubtitle =
          (s.customerLocation != null && s.customerLocation!.trim().isNotEmpty)
              ? s.customerLocation!.trim()
              : 'Sales Order';

      UnifiedOrderStatus status;
      String statusLabel;
      switch (s.status) {
        case SalesOrderStatus.completed:
          status = UnifiedOrderStatus.completed;
          statusLabel = 'Completed';
          break;
        case SalesOrderStatus.preparation:
        case SalesOrderStatus.painting:
          status = UnifiedOrderStatus.inTransit;
          statusLabel =
              s.status == SalesOrderStatus.painting ? 'In Coating' : 'In Production';
          break;
        case SalesOrderStatus.review:
          status = UnifiedOrderStatus.pending;
          statusLabel = 'Pending Review';
          break;
        case SalesOrderStatus.cancelled:
          status = UnifiedOrderStatus.pending;
          statusLabel = 'Cancelled';
          break;
        case SalesOrderStatus.draft:
          status = UnifiedOrderStatus.processing;
          statusLabel = 'Draft';
          break;
      }

      final double totalMass = s.actualScaleMass ??
          s.theoreticalCadMass ??
          s.items.fold<double>(
              0.0,
              (sum, item) =>
                  sum +
                  (item.actualWeight ?? (item.unitWeight ?? 0.0) * item.quantity));

      list.add(DashboardOrderItem(
        id: s.id,
        orderNumber:
            s.orderNumber.startsWith('#') ? s.orderNumber : '#${s.orderNumber}',
        type: OrderType.sales,
        partyName: partyName,
        partySubtitle: partySubtitle,
        amount: totalMass,
        status: status,
        statusLabel: statusLabel,
        date: s.date,
        salesOrder: s,
      ));
    }

    for (final p in purchases) {
      final partyName =
          (p.supplierName != null && p.supplierName!.trim().isNotEmpty)
              ? p.supplierName!.trim()
              : 'Supplier';
      final partySubtitle =
          (p.plantLocation != null && p.plantLocation!.trim().isNotEmpty)
              ? p.plantLocation!.trim()
              : (p.dockBay ?? 'Purchase Order');

      UnifiedOrderStatus status;
      String statusLabel;
      switch (p.status) {
        case PurchaseOrderStatus.received:
          status = UnifiedOrderStatus.completed;
          statusLabel = 'Received';
          break;
        case PurchaseOrderStatus.confirmed:
        case PurchaseOrderStatus.partial:
          status = UnifiedOrderStatus.inTransit;
          statusLabel = p.status == PurchaseOrderStatus.partial
              ? 'Partially Received'
              : 'Confirmed';
          break;
        case PurchaseOrderStatus.draft:
          status = UnifiedOrderStatus.processing;
          statusLabel = 'Draft PO';
          break;
        case PurchaseOrderStatus.cancelled:
          status = UnifiedOrderStatus.pending;
          statusLabel = 'Cancelled';
          break;
        case PurchaseOrderStatus.inReview:
        case PurchaseOrderStatus.submitted:
          status = UnifiedOrderStatus.pending;
          statusLabel = 'In Review';
          break;
      }

      list.add(DashboardOrderItem(
        id: p.id,
        orderNumber: p.poNumber.startsWith('#') ? p.poNumber : '#${p.poNumber}',
        type: OrderType.purchase,
        partyName: partyName,
        partySubtitle: partySubtitle,
        amount: p.totalEstimatedWeight,
        status: status,
        statusLabel: statusLabel,
        date: p.expectedArrivalDate ?? DateTime.now(),
        purchaseOrder: p,
      ));
    }

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  void setFilterIndex(int index) {
    if (state.activeFilterIndex == index) return;
    state = state.copyWith(activeFilterIndex: index);
  }

  Future<void> refresh() async {
    await loadDashboardData(isInitial: false);
  }
}

// Backward-compatible individual providers for existing dependencies
final dashboardSummaryProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final dashState = ref.watch(dashboardNotifierProvider);
  return {
    'totalUniqueItems': dashState.totalUniqueItems,
    'totalStock': dashState.totalStock,
    'lowStockItems': dashState.lowStockItems,
    'totalSystems': dashState.totalSystems,
  };
});

final dashboardDistributionProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(analyticsRepositoryProvider);
  try {
    return await repo.getDistribution();
  } catch (_) {
    return const {
      'byLocation': [],
      'bySystem': [],
      'byGroup': [],
      'byColor': [],
    };
  }
});

final recentAlertsProvider = FutureProvider<List<AlertItem>>((ref) async {
  final dashState = ref.watch(dashboardNotifierProvider);
  return dashState.criticalAlerts;
});

final unreadNotificationsCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(notificationRepositoryProvider);
  try {
    return await repo.getUnreadCount();
  } catch (_) {
    return 0;
  }
});
