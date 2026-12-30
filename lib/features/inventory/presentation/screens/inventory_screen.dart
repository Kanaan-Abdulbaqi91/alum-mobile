import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/inventory_provider.dart';
import '../providers/quantity_adjustments_provider.dart';
import '../../theme/inventory_theme.dart';
import '../widgets/inventory_card.dart';
import '../widgets/inventory_skeleton_card.dart';
import '../widgets/inventory_scanner_sheet.dart';
import '../widgets/inventory_image_lightbox.dart';
import '../widgets/inventory_transfer_dialog.dart';
import '../widgets/inventory_move_bin_dialog.dart';
import '../widgets/inventory_adjust_stock_dialog.dart';
import '../widgets/inventory_qa_specs_dialog.dart';
import '../widgets/inventory_sort_sheet.dart';
import '../widgets/inventory_filter_sheet.dart';
import '../widgets/stock_adjustments_tab.dart';
import 'new_item_screen.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/auth/rbac.dart';
import '../../../../core/widgets/albar_page_layout.dart';
import '../../../../data/models/user.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  final String? initialTab; // 'items' | 'adjustments'
  final String? initialSearch;
  final String? initialColorId;
  final String? initialLocationId;
  final String? initialSystemId;
  final String? initialGroupId;

  const InventoryScreen({
    super.key,
    this.initialTab,
    this.initialSearch,
    this.initialColorId,
    this.initialLocationId,
    this.initialSystemId,
    this.initialGroupId,
  });

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late String _activeTab;

  // Toast banner state
  String? _toastMessage;
  bool _showToast = false;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab == 'adjustments' ? 'adjustments' : 'items';
    _scrollController.addListener(_onScroll);
    if (widget.initialSearch != null && widget.initialSearch!.isNotEmpty) {
      _searchController.text = widget.initialSearch!;
    }
    if (widget.initialSearch != null ||
        widget.initialColorId != null ||
        widget.initialLocationId != null ||
        widget.initialSystemId != null ||
        widget.initialGroupId != null) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(inventoryProvider.notifier).applyInitialFilters(
              search: widget.initialSearch,
              colorId: widget.initialColorId,
              locationId: widget.initialLocationId,
              systemId: widget.initialSystemId,
              groupId: widget.initialGroupId,
            );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(inventoryProvider.notifier).loadMore();
    }
  }

  void _triggerToast(String message) {
    setState(() {
      _toastMessage = message;
      _showToast = true;
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() => _showToast = false);
      }
    });
  }

  void _openBarcodeScanner() {
    InventoryScannerSheet.show(
      context,
      onCodeDetected: (scannedCode) {
        _searchController.text = scannedCode;
        ref.read(inventoryProvider.notifier).setSearchQuery(scannedCode);
        _triggerToast('Applied scanned code: $scannedCode');
      },
    );
  }

  void _openVoiceSearch() {
    _triggerToast('Voice recognition active: "Listening for SKU, Bay or Heat Lot..."');
  }

  void _showSortSheet(InventoryState state) {
    InventorySortSheet.show(
      context,
      currentSortBy: state.sortBy,
      currentSortOrder: state.sortOrder,
      onSelectSort: (sortBy, sortOrder) {
        ref.read(inventoryProvider.notifier).setSort(sortBy, sortOrder: sortOrder);
        _triggerToast('Sorted by: ${sortBy.toUpperCase()} ($sortOrder)');
      },
    );
  }

  void _showLanguageSelector() {
    final currentLocale = ref.read(localeProvider).languageCode;

    showModalBottomSheet(
      context: context,
      backgroundColor: InventoryTheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Select Language & Yard Locale',
                  style: InventoryTheme.headlineSm(),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Text('🇺🇸', style: TextStyle(fontSize: 22)),
                  title: const Text('English (LTR)'),
                  trailing: currentLocale == 'en'
                      ? const Icon(Icons.check, color: InventoryTheme.secondary)
                      : null,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale('en');
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Text('🇸🇦', style: TextStyle(fontSize: 22)),
                  title: const Text('العربية (RTL)'),
                  trailing: currentLocale == 'ar'
                      ? const Icon(Icons.check, color: InventoryTheme.secondary)
                      : null,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale('ar');
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Text('🇮🇱', style: TextStyle(fontSize: 22)),
                  title: const Text('עברית (RTL)'),
                  trailing: currentLocale == 'he'
                      ? const Icon(Icons.check, color: InventoryTheme.secondary)
                      : null,
                  onTap: () {
                    ref.read(localeProvider.notifier).setLocale('he');
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventoryState = ref.watch(inventoryProvider);
    final authState = ref.watch(authProvider);
    final rbac = ref.watch(rbacProvider);
    final role = authState.user?.role;
    final canSeeAdjustmentsTab = rbac.can('inventory:approve') ||
        role == UserRole.admin ||
        role == UserRole.manager ||
        role == UserRole.superAdmin;
    final pendingAdjustmentsCount = canSeeAdjustmentsTab
        ? ref.watch(quantityAdjustmentsProvider.select((s) => s.pendingCount))
        : 0;
    final effectiveTab = canSeeAdjustmentsTab ? _activeTab : 'items';

    return AlbarPageLayout(
      brandTitle: 'Alum Pro',
      onSearchTap: () {
        if (effectiveTab != 'items') {
          setState(() => _activeTab = 'items');
        }
        _searchFocusNode.requestFocus();
      },
      scrollable: false,
      backgroundColor: InventoryTheme.surface,
      body: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: effectiveTab == 'items' ? _buildDualFloatingActions() : null,
        body: Stack(
          children: [
            Column(
              children: [
                if (canSeeAdjustmentsTab)
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    color: InventoryTheme.surface,
                    child: Row(
                      children: [
                        Expanded(
                          child: _InventoryTabPill(
                            label: 'Inventory Items',
                            selected: effectiveTab == 'items',
                            onTap: () => setState(() => _activeTab = 'items'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _InventoryTabPill(
                            label: 'Stock Adjustments',
                            badgeCount: pendingAdjustmentsCount,
                            selected: effectiveTab == 'adjustments',
                            onTap: () => setState(() => _activeTab = 'adjustments'),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: effectiveTab == 'adjustments'
                      ? StockAdjustmentsTab(onToast: _triggerToast)
                      : RefreshIndicator(
                          color: InventoryTheme.secondary,
                          backgroundColor: InventoryTheme.surfaceContainerLowest,
                          onRefresh: () => ref.read(inventoryProvider.notifier).refresh(),
                          child: CustomScrollView(
                            controller: _scrollController,
                            slivers: [
                              // 2. Sticky Search & Horizontal Filter Ribbon
                              SliverPersistentHeader(
                                pinned: true,
                                delegate: _StickyHeaderDelegate(
                                  searchController: _searchController,
                                  searchFocusNode: _searchFocusNode,
                                  onSearchChanged: (query) {
                                    ref.read(inventoryProvider.notifier).setSearchQuery(query);
                                  },
                                  onClearSearch: () {
                                    _searchController.clear();
                                    ref.read(inventoryProvider.notifier).clearSearch();
                                  },
                                  onScanTap: _openBarcodeScanner,
                                  onVoiceTap: _openVoiceSearch,
                                  inventoryState: inventoryState,
                                  onCategorySelected: (catId) {
                                    ref.read(inventoryProvider.notifier).selectCategory(catId);
                                  },
                                  onToggleCritical: () {
                                    ref.read(inventoryProvider.notifier).toggleCriticalLowStock();
                                  },
                                ),
                              ),

                              // 3. Feed Telemetry & Sort Controller
                              SliverToBoxAdapter(
                                child: _buildFeedTelemetryBar(inventoryState),
                              ),

                              // 4. Inventory Item Cards Feed
                              _buildInventoryFeed(inventoryState),

                              // 5. Offline Buffer Sync Footer Banner
                              SliverToBoxAdapter(
                                child: _buildOfflineSyncBanner(inventoryState),
                              ),

                              // Bottom padding for FAB & safe area
                              const SliverToBoxAdapter(
                                child: SizedBox(height: 96),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),

            // Floating Quick-Action Toast with UNDO
            if (_showToast && _toastMessage != null)
              _buildQuickActionToast(),
          ],
        ),
      ),
    );
  }

  // Top App Bar
  Widget _buildSliverAppBar(AuthState authState, InventoryState state) {
    final operatorName = authState.user?.name ?? 'Kanaan (Supervisor)';
    final unreadAlerts = state.criticalLowCount;

    return SliverAppBar(
      pinned: false,
      floating: true,
      elevation: 0,
      backgroundColor: InventoryTheme.surface.withValues(alpha: 0.95),
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      toolbarHeight: 64,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo & Plant Live Telemetry
          Row(
            children: [
              Text(
                'Alum Pro',
                style: InventoryTheme.headlineMd(weight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              // Live Pulsing Dot & Plant Name
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: InventoryTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: InventoryTheme.outlineVariant, width: 0.8),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: InventoryTheme.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Plant 04 · Live',
                      style: InventoryTheme.labelSm(
                        color: InventoryTheme.onSurfaceVariant,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Header Actions
          Row(
            children: [
              // Search focus icon
              IconButton(
                icon: const Icon(Icons.search_rounded, size: 22, color: InventoryTheme.onSurfaceVariant),
                onPressed: () {
                  _searchFocusNode.requestFocus();
                },
                tooltip: 'Focus Search',
              ),

              // Notifications bell with badge
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 22, color: InventoryTheme.onSurfaceVariant),
                    onPressed: () {
                      try {
                        context.push('/notifications');
                      } catch (_) {
                        context.go('/notifications');
                      }
                    },
                    tooltip: 'Notifications',
                  ),
                  if (unreadAlerts > 0)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: InventoryTheme.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),

              // Operator Avatar / Language Trigger
              GestureDetector(
                onTap: _showLanguageSelector,
                child: Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(left: 4),
                  decoration: const BoxDecoration(
                    color: InventoryTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      operatorName.isNotEmpty ? operatorName[0].toUpperCase() : 'A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Feed Telemetry Bar & Sort Selector
  Widget _buildFeedTelemetryBar(InventoryState state) {
    String sortLabel;
    switch (state.sortBy) {
      case 'quantity':
        sortLabel = state.sortOrder == 'desc' ? 'SORT: HIGH QTY' : 'SORT: LOW QTY';
        break;
      case 'bay':
        sortLabel = 'SORT: BAY';
        break;
      case 'code':
        sortLabel = 'SORT: SKU';
        break;
      case 'name':
        sortLabel = 'SORT: NAME';
        break;
      case 'critical':
      default:
        sortLabel = 'SORT: CRITICAL';
        break;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            // Section Title
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: InventoryTheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    'YARD INVENTORY FEED',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: InventoryTheme.labelMd(
                      color: InventoryTheme.onSurface,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${state.totalCount})',
                  style: InventoryTheme.labelSm(
                    color: InventoryTheme.outline,
                  ),
                ),
              ],
            ),

            // Filter & Sort Selectors
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: InventoryTheme.surfaceContainerLowest,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (_) => const InventoryFilterSheet(),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: state.activeAdvancedFilterCount > 0
                          ? InventoryTheme.secondary.withValues(alpha: 0.12)
                          : InventoryTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                      border: Border.all(
                        color: state.activeAdvancedFilterCount > 0
                            ? InventoryTheme.secondary
                            : InventoryTheme.outlineVariant,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: state.activeAdvancedFilterCount > 0
                              ? InventoryTheme.secondary
                              : InventoryTheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            state.activeAdvancedFilterCount > 0
                                ? 'Filters (${state.activeAdvancedFilterCount})'
                                : 'Filters',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InventoryTheme.labelSm(
                              color: state.activeAdvancedFilterCount > 0
                                  ? InventoryTheme.secondary
                                  : InventoryTheme.onSurfaceVariant,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _showSortSheet(state),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: InventoryTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                      border: Border.all(color: InventoryTheme.outlineVariant, width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            sortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InventoryTheme.labelSm(
                              color: InventoryTheme.onSurfaceVariant,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.swap_vert_rounded,
                          size: 15,
                          color: InventoryTheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Inventory Cards Feed
  Widget _buildInventoryFeed(InventoryState state) {
    if (state.isLoading) {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => const InventorySkeletonCard(),
          childCount: 4,
        ),
      );
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 48, color: InventoryTheme.warning),
                const SizedBox(height: 12),
                Text('Yard Connection Interrupted', style: InventoryTheme.headlineSm()),
                const SizedBox(height: 6),
                Text(
                  state.errorMessage!,
                  style: InventoryTheme.bodySm(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ref.read(inventoryProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('RETRY CONNECTION'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: InventoryTheme.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state.items.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: InventoryTheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.inventory_2_outlined, size: 48, color: InventoryTheme.outline),
                ),
                const SizedBox(height: 16),
                Text('No Items Match Filter Criteria', style: InventoryTheme.headlineSm()),
                const SizedBox(height: 6),
                Text(
                  'Try clearing the search query or changing active category filters.',
                  style: InventoryTheme.bodySm(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    _searchController.clear();
                    ref.read(inventoryProvider.notifier).clearSearch();
                    ref.read(inventoryProvider.notifier).selectCategory('all');
                  },
                  child: const Text('CLEAR ALL FILTERS'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24.0),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            );
          }

          final item = state.items[index];
          return InventoryCard(
            item: item,
            onQuickTransfer: () {
              InventoryTransferDialog.show(
                context,
                item: item,
                onConfirm: (targetLoc, qty, notes) async {
                  await ref.read(inventoryProvider.notifier).executeQuickTransfer(
                        itemId: item.id,
                        targetLocation: targetLoc,
                        transferQuantity: qty,
                        destinationNotes: notes,
                      );
                  _triggerToast('Transfer of $qty ${item.unitOfMeasure} dispatched to $targetLoc');
                },
              );
            },
            onMoveBin: () {
              InventoryMoveBinDialog.show(
                context,
                item: item,
                onConfirm: (bay, rack) async {
                  await ref.read(inventoryProvider.notifier).executeMoveBin(
                        itemId: item.id,
                        targetBay: bay,
                        rackShelf: rack,
                      );
                  _triggerToast('Item relocated to $bay ($rack)');
                },
              );
            },
            onAdjustStock: () {
              InventoryAdjustStockDialog.show(
                context,
                item: item,
                onSubmit: (data) async {
                  await ref.read(inventoryProvider.notifier).submitQuantityAdjustment(
                        itemId: item.id,
                        adjustmentType: data.adjustmentType,
                        value: data.value,
                        reasonCategory: data.reasonCategory,
                        notes: data.notes,
                      );
                  _triggerToast('Stock adjustment submitted for manager approval');
                },
              );
            },
            onInspectQASpecs: () {
              InventoryQASpecsDialog.show(context, item: item);
            },
            onEdit: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => NewItemScreen(item: item)),
              );
            },
            onDelete: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Deprovision Item'),
                  content: Text('Are you sure you want to deprovision ${item.effectiveCode} from yard stock?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete Item', style: TextStyle(color: InventoryTheme.error)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(inventoryProvider.notifier).deleteItem(item.id);
                _triggerToast('Item ${item.effectiveCode} removed from inventory');
              }
            },
            onImageTap: () {
              InventoryImageLightbox.show(context, item);
            },
          );
        },
        childCount: state.items.length + (state.isFetchingMore ? 1 : 0),
      ),
    );
  }

  // Offline Sync Telemetry Footer Banner
  Widget _buildOfflineSyncBanner(InventoryState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: InventoryTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
          border: Border.all(color: InventoryTheme.outlineVariant, width: 1.0),
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: InventoryTheme.secondaryFixed,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: state.isOfflineSyncing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: InventoryTheme.onSecondaryFixed,
                              ),
                            )
                          : const Icon(Icons.sync_rounded, size: 20, color: InventoryTheme.onSecondaryFixed),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Offline Buffer Sync',
                          style: InventoryTheme.headlineSm(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Last synced ${state.lastSyncedText} · ${state.pendingOfflineMovesCount} pending moves queued',
                          style: InventoryTheme.bodySm(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: InventoryTheme.surfaceContainer,
                foregroundColor: InventoryTheme.secondary,
                elevation: 0,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: state.isOfflineSyncing
                  ? null
                  : () async {
                      await ref.read(inventoryProvider.notifier).syncOfflineBuffer();
                      _triggerToast('Offline Buffer Synchronized · All 4 queued yard moves confirmed');
                    },
              child: Text(
                'SYNC NOW',
                style: InventoryTheme.labelSm(
                  color: InventoryTheme.secondary,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Floating Quick-Action Toast with UNDO
  Widget _buildQuickActionToast() {
    return Positioned(
      bottom: 84,
      left: 16,
      right: 16,
      child: AnimatedOpacity(
        opacity: _showToast ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 250),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: InventoryTheme.success, size: 20),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.55,
                    ),
                    child: Text(
                      _toastMessage ?? '',
                      style: InventoryTheme.bodySm(color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  setState(() => _showToast = false);
                },
                child: Text(
                  'UNDO',
                  style: InventoryTheme.labelSm(
                    color: InventoryTheme.anodizedCyan,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Dual Action Floating Button
  Widget _buildDualFloatingActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Scan Button
        FloatingActionButton.extended(
          heroTag: 'fab_scan',
          elevation: 3,
          backgroundColor: InventoryTheme.primarySlate,
          foregroundColor: Colors.white,
          onPressed: _openBarcodeScanner,
          icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
          label: Text('SCAN', style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),

        // Add Item Button
        FloatingActionButton.extended(
          heroTag: 'fab_add',
          elevation: 3,
          backgroundColor: InventoryTheme.secondary,
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(builder: (_) => const NewItemScreen()),
            );
          },
          icon: const Icon(Icons.add, size: 20),
          label: Text('NEW ITEM', style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700)),
        ),
      ],
    );
  }
}

// Sticky Header Delegate for Search Input + Category Chips
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final void Function(String query) onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onScanTap;
  final VoidCallback onVoiceTap;
  final InventoryState inventoryState;
  final void Function(String catId) onCategorySelected;
  final VoidCallback onToggleCritical;

  _StickyHeaderDelegate({
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onScanTap,
    required this.onVoiceTap,
    required this.inventoryState,
    required this.onCategorySelected,
    required this.onToggleCritical,
  });

  @override
  double get minExtent => 116.0;

  @override
  double get maxExtent => 116.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final activeCat = inventoryState.selectedGroupId;
    final isCriticalActive = inventoryState.isLowStockOnly || activeCat == 'critical';

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          color: InventoryTheme.surface.withValues(alpha: 0.94),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: Column(
            children: [
              // 1. Search Bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: InventoryTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                  border: Border.all(color: InventoryTheme.outlineVariant, width: 1.0),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x06000000),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: InventoryTheme.outline,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        focusNode: searchFocusNode,
                        style: InventoryTheme.bodyMd(),
                        decoration: const InputDecoration(
                          hintText: 'Scan SKU, Heat Lot, Bay or Name...',
                          hintStyle: TextStyle(
                            color: InventoryTheme.outline,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                        onChanged: onSearchChanged,
                      ),
                    ),

                    // Clear button
                    if (searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18, color: InventoryTheme.outline),
                        onPressed: onClearSearch,
                        tooltip: 'Clear search',
                      ),

                    // Camera Barcode Button
                    InkWell(
                      onTap: onScanTap,
                      borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: InventoryTheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 18,
                          color: InventoryTheme.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Voice Search Button
                    InkWell(
                      onTap: onVoiceTap,
                      borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: InventoryTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                        ),
                        child: const Icon(
                          Icons.mic_none_rounded,
                          size: 18,
                          color: InventoryTheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // 2. Horizontal Category Chips Carousel
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // ALL STOCK chip
                    _buildChip(
                      label: 'ALL STOCK',
                      count: inventoryState.totalCount > 0 ? '${inventoryState.totalCount}' : '1,248',
                      isSelected: activeCat == 'all' && !isCriticalActive,
                      onTap: () => onCategorySelected('all'),
                    ),
                    const SizedBox(width: 8),

                    // CRITICAL LOW STOCK chip
                    _buildCriticalChip(
                      count: inventoryState.criticalLowCount,
                      isSelected: isCriticalActive,
                      onTap: onToggleCritical,
                    ),
                    const SizedBox(width: 8),

                    // Material Groups Chips
                    ...inventoryState.groups.map((group) {
                      final isSelected = activeCat == group.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _buildChip(
                          label: group.name.toUpperCase(),
                          count: group.count != null ? '${group.count}' : null,
                          isSelected: isSelected,
                          onTap: () => onCategorySelected(group.id),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    String? count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? InventoryTheme.primary : InventoryTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? InventoryTheme.primary : InventoryTheme.outlineVariant,
            width: 1.0,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: InventoryTheme.labelSm(
                color: isSelected ? InventoryTheme.onPrimary : InventoryTheme.onSurfaceVariant,
                weight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 5),
              Text(
                count,
                style: InventoryTheme.labelSm(
                  color: isSelected
                      ? InventoryTheme.onPrimary.withValues(alpha: 0.75)
                      : InventoryTheme.outline,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCriticalChip({
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? InventoryTheme.error : InventoryTheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? InventoryTheme.error : InventoryTheme.onErrorContainer.withValues(alpha: 0.3),
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 14,
              color: isSelected ? Colors.white : InventoryTheme.onErrorContainer,
            ),
            const SizedBox(width: 4),
            Text(
              'CRITICAL LOW',
              style: InventoryTheme.labelSm(
                color: isSelected ? Colors.white : InventoryTheme.onErrorContainer,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white24 : InventoryTheme.onErrorContainer.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: InventoryTheme.labelSm(
                  color: isSelected ? Colors.white : InventoryTheme.onErrorContainer,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.inventoryState != inventoryState ||
        oldDelegate.searchController.text != searchController.text;
  }
}

class _InventoryTabPill extends StatelessWidget {
  final String label;
  final int badgeCount;
  final bool selected;
  final VoidCallback onTap;

  const _InventoryTabPill({
    required this.label,
    this.badgeCount = 0,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? InventoryTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? InventoryTheme.primary : InventoryTheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InventoryTheme.labelSm(
                  color: selected ? Colors.white : InventoryTheme.primarySlate,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? Colors.white24 : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : const Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
