import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/albar_page_layout.dart';
import '../../data/repositories/analytics_repository.dart';
import 'dashboard_provider.dart';
import 'theme/dashboard_style.dart';
import 'widgets/welcome_and_telemetry_header.dart';
import 'widgets/quick_operations_bar.dart';
import 'widgets/executive_kpi_grid.dart';
import 'widgets/consolidated_orders_feed.dart';
import 'widgets/shortage_alerts_card.dart';
import 'widgets/facility_telemetry_card.dart';
import 'widgets/recent_activity_card.dart';
import 'widgets/floating_action_dock.dart';
import 'widgets/barcode_scan_modal.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(dashboardNotifierProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      notifier.pausePolling();
    } else if (state == AppLifecycleState.resumed) {
      notifier.resumePolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleOrderTapped(DashboardOrderItem order) {
    if (order.isSales) {
      context.go('/orders/sales/detail?id=${order.id}');
    } else {
      context.go('/orders/purchase/detail?id=${order.id}');
    }
  }

  void _handleActivityTapped(RecentActivityItem activity) {
    if (activity.entityId.isEmpty) return;
    if (activity.isSalesOrder) {
      context.go('/orders/sales/detail?id=${activity.entityId}');
    } else {
      context.go('/orders/purchase/detail?id=${activity.entityId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashState = ref.watch(dashboardNotifierProvider);
    final dashNotifier = ref.read(dashboardNotifierProvider.notifier);
    final authState = ref.watch(authProvider);
    final locale = ref.watch(localeProvider);

    final activeLangCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? locale.languageCode;
    final userName = authState.user?.name ?? 'User';

    return AlbarPageLayout(
      brandTitle: 'Alum Pro',
      backgroundColor: AppColors.canvasLight,
      scrollable: false,
      onRefresh: () async {
        await dashNotifier.refresh();
      },
      body: Stack(
        children: [
          // Main Scrollable Content
          RefreshIndicator(
            color: AppColors.stitchSecondary,
            backgroundColor: AppColors.white,
            onRefresh: () async {
              await dashNotifier.refresh();
            },
            child: dashState.isLoading
                ? _buildSkeletonLoading(context)
                : SingleChildScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(top: 16.0, bottom: 90.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Error Notification if any
                        if (dashState.errorMessage != null) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: DashboardStyle.cardOutline),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.cloud_done_outlined, size: 16, color: AppColors.stitchSecondary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      dashState.errorMessage!,
                                      style: DashboardStyle.labelCaption(color: AppColors.slate700),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => dashNotifier.refresh(),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(40, 24),
                                    ),
                                    child: const Text('Refresh', style: TextStyle(fontSize: 11)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Section A: Operational Welcome Header & Live Telemetry Pill
                        WelcomeAndTelemetryHeader(
                          userName: userName,
                          lastSyncTime: dashState.lastSyncTime,
                          isRefreshing: dashState.isRefreshing,
                          onRefresh: () => dashNotifier.refresh(),
                        ),
                        const SizedBox(height: 18),

                        // Section B: Quick Operations Action Bar
                        QuickOperationsBar(
                          onScanBarcode: () => BarcodeScanModal.show(context),
                          onNewOrder: () => context.go('/orders/sales/form'),
                          onReplenishPo: () => context.go('/orders/purchase/form'),
                          onReports: () => context.go('/inventory'),
                        ),
                        const SizedBox(height: 20),

                        // Section C: Executive KPI Metric Cards (2x2 Grid)
                        ExecutiveKpiGrid(
                          totalUniqueItems: dashState.totalUniqueItems,
                          totalStock: dashState.totalStock,
                          fulfillmentRate: dashState.fulfillmentRate,
                          lowStockItems: dashState.lowStockItems,
                          criticalShortages: dashState.criticalAlertsCount,
                          trendPct: dashState.trendPct,
                          isLoading: dashState.isLoading,
                        ),
                        const SizedBox(height: 22),

                        // Section D: Consolidated Orders Feed (Unified Sales & POs)
                        ConsolidatedOrdersFeed(
                          orders: dashState.filteredOrders,
                          activeFilterIndex: dashState.activeFilterIndex,
                          onFilterChanged: (index) => dashNotifier.setFilterIndex(index),
                          onOrderTapped: _handleOrderTapped,
                        ),
                        const SizedBox(height: 22),

                        // Section E: Inventory Shortage Alerts & Quick Replenishment
                        ShortageAlertsCard(
                          criticalAlerts: dashState.criticalAlerts,
                          activeLocale: activeLangCode,
                          onAlertTapped: (alert) {
                            final q = Uri.encodeComponent(
                              alert.itemCode.isNotEmpty && alert.itemCode != '-'
                                  ? alert.itemCode
                                  : alert.itemName,
                            );
                            context.go('/inventory?search=$q');
                          },
                          onTriggerReplenish: () =>
                              context.go('/orders/purchase/form?fromAlerts=critical'),
                        ),
                        const SizedBox(height: 22),

                        // Section F: Live Store Status (Top Finish Batches & Warehouse Locations)
                        FacilityTelemetryCard(
                          storeStatus: dashState.storeStatus,
                          onColorTapped: (colorStat) {
                            if (colorStat.id.isNotEmpty) {
                              context.go('/inventory?colorId=${Uri.encodeComponent(colorStat.id)}');
                            }
                          },
                          onLocationTapped: (locStat) {
                            if (locStat.id.isNotEmpty) {
                              context.go('/inventory?locationId=${Uri.encodeComponent(locStat.id)}');
                            }
                          },
                        ),
                        const SizedBox(height: 22),

                        // Section G: Live Recent Activity Feed
                        RecentActivityCard(
                          activities: dashState.recentActivities,
                          onActivityTapped: _handleActivityTapped,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
          ),

          // Section H: Persistent Mobile Floating Action Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.canvasLight,
                    AppColors.canvasLight.withValues(alpha: 0.95),
                    AppColors.canvasLight.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: FloatingActionDock(
                  onScan: () => BarcodeScanModal.show(context),
                  onNewOrder: () => context.go('/orders/sales/form'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoading(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 180,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.slate200,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.slate200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: 140,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.slate200,
              borderRadius: BorderRadius.circular(9999),
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: List.generate(4, (_) {
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.slate200,
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.slate200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }
}
