import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'data/models/plant_notification_model.dart';
import 'notification_router.dart';
import 'presentation/providers/notifications_provider.dart';
import 'presentation/widgets/audit_header_row.dart';
import 'presentation/widgets/empty_logs_placeholder.dart';
import 'presentation/widgets/live_telemetry_status_bar.dart';
import 'presentation/widgets/notification_feed_card.dart';
import 'presentation/widgets/notifications_toast_banner.dart';
import 'presentation/widgets/segmented_filter_pills_bar.dart';
import 'presentation/widgets/sticky_notifications_app_bar.dart';
import 'theme/notifications_theme.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchActive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchToggle() {
    setState(() {
      _isSearchActive = !_isSearchActive;
      if (!_isSearchActive) {
        _searchController.clear();
        ref.read(notificationsProvider.notifier).setSearchQuery('');
      }
    });
  }

  void _handleCardAction(PlantNotificationModel item) {
    final notifier = ref.read(notificationsProvider.notifier);

    if (item.notificationType != null || item.entityType != null) {
      final route = routeForNotification(
        entityType: item.entityType,
        entityId: item.entityId,
        type: item.notificationType,
        actionUrl: item.deepLink,
      );
      if (route.isNotEmpty) {
        context.push(route);
        return;
      }
    }

    switch (item.actionType) {
      case NotificationActionType.viewTelemetry:
        notifier.showToast('Routing to Extrusion Press Line 02 live telemetry');
        context.push('/alerts');
        break;

      case NotificationActionType.reviewSo:
        notifier.showToast('Opening Commercial Review for SO-2026-1049');
        try {
          context.push('/orders/sales/detail?id=so-2026-1049');
        } catch (_) {
          context.push('/orders');
        }
        break;

      case NotificationActionType.triggerPr:
        // Deep-link to CreatePurchaseOrderScreen with SKU prefilled
        notifier.showToast('Draft Purchase Requisition generated for SKU TB-PL-24');
        context.push('/orders/purchase/form?itemId=TB-PL-24');
        break;

      case NotificationActionType.reviewInventoryAdjustment:
        context.push('/inventory?tab=adjustments');
        break;

      case NotificationActionType.none:
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    final groupedEntries = state.groupedByDate.entries.toList();
    final hasNoLogs = state.filteredNotifications.isEmpty;

    return Scaffold(
      backgroundColor: NotificationsTheme.canvasBase,
      body: Stack(
        children: [
          // Main Scrollable Area with Pull-to-Refresh
          RefreshIndicator(
            color: NotificationsTheme.secondary,
            backgroundColor: NotificationsTheme.surfaceContainerLowest,
            displacement: 80,
            onRefresh: () async {
              await notifier.syncFeed();
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // 1. Pinned Sticky Top App Bar
                SliverToBoxAdapter(
                  child: StickyNotificationsAppBar(
                    unreadCount: state.unresolvedCount,
                    isSearchActive: _isSearchActive,
                    searchController: _searchController,
                    onSearchTap: _handleSearchToggle,
                    onSearchChanged: (query) => notifier.setSearchQuery(query),
                    onSearchClose: _handleSearchToggle,
                    onNotificationsTap: () {
                      notifier.syncFeed();
                    },
                    onProfileTap: () {
                      context.push('/users');
                    },
                  ),
                ),

                // 2. Audit & Logs Header Row + "Mark All Read" Action Button
                SliverToBoxAdapter(
                  child: AuditHeaderRow(
                    isMarkingAllRead: state.isMarkingAllRead,
                    isAllMarkedRead: state.isAllMarkedRead || state.unresolvedCount == 0,
                    onMarkAllRead: () => notifier.markAllRead(),
                    onSearchTap: _handleSearchToggle,
                  ),
                ),

                // 3. Live Telemetry Status Bar ("Active Feed" & Live Pulse)
                SliverToBoxAdapter(
                  child: LiveTelemetryStatusBar(
                    unresolvedCount: state.unresolvedCount,
                    isLive: state.isTelemetryLive,
                  ),
                ),

                // 4. Horizontally Scrollable Segmented Filter Pills Bar
                SliverToBoxAdapter(
                  child: SegmentedFilterPillsBar(
                    selectedFilter: state.selectedFilter,
                    countAll: state.countFor(NotificationCategory.all),
                    countProduction: state.countFor(NotificationCategory.production),
                    countCommercial: state.countFor(NotificationCategory.commercial),
                    countSecurity: state.countFor(NotificationCategory.security),
                    countSystem: state.countFor(NotificationCategory.system),
                    onSelectFilter: (filter) => notifier.selectFilter(filter),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 8),
                ),

                // 5. Empty State Component (if no cards match selected filter)
                if (hasNoLogs)
                  SliverToBoxAdapter(
                    child: EmptyLogsPlaceholder(
                      onResetFilter: () => notifier.resetFilters(),
                    ),
                  )
                else
                  // 6. Chronological Sections Feed
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, groupIndex) {
                          final group = groupedEntries[groupIndex];
                          final dateTitle = group.key;
                          final items = group.value;

                          // Split dateTitle into prefix and formatted date
                          final isToday = dateTitle.toLowerCase().contains('today');
                          final parts = dateTitle.split('·');
                          final labelTag = parts.first.trim();
                          final dateText = parts.length > 1 ? parts[1].trim() : '';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Section Header Row
                              Padding(
                                padding: const EdgeInsets.only(top: 12, bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          labelTag.toUpperCase(),
                                          style: NotificationsTheme.labelSm(
                                            color: NotificationsTheme.onSurfaceVariant,
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                        Container(
                                          width: 4,
                                          height: 4,
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: NotificationsTheme.outline,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        Text(
                                          dateText,
                                          style: NotificationsTheme.labelSm(
                                            color: NotificationsTheme.onSurfaceVariant,
                                            weight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${items.length} updates',
                                      style: NotificationsTheme.labelSm(
                                        color: isToday
                                            ? NotificationsTheme.secondary
                                            : NotificationsTheme.onSurfaceVariant,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Notification Cards in this Date Section
                              ...items.map((item) {
                                return NotificationFeedCard(
                                  item: item,
                                  onActionTap: _handleCardAction,
                                  onCardTap: (id) => notifier.markSingleRead(id),
                                );
                              }),
                            ],
                          );
                        },
                        childCount: groupedEntries.length,
                      ),
                    ),
                  ),

                // Bottom padding to clear bottom navigation bar
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
          ),

          // 8. Industrial Toast / Feedback Banner
          if (state.toastMessage != null)
            NotificationsToastBanner(
              message: state.toastMessage!,
              onDismiss: () => notifier.showToast(''),
            ),
          if (state.errorMessage != null)
            NotificationsToastBanner(
              message: state.errorMessage!,
              isError: true,
              onDismiss: () => notifier.showToast(''),
            ),
        ],
      ),
    );
  }
}
