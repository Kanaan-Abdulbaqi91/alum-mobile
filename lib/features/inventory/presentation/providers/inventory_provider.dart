import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/inventory_response.dart';
import '../../data/models/item_model.dart';
import '../../data/models/lookup_models.dart';
import '../../data/repositories/inventory_repository.dart';
import 'quantity_adjustments_provider.dart';

class InventoryState {
  final List<ItemModel> items;
  final bool isLoading;
  final bool isFetchingMore;
  final String searchQuery;
  final String? selectedGroupId; // 'all', 'critical', or specific group id
  final String? selectedSystemId;
  final String? selectedLocationId;
  final String? selectedColorId;
  final bool isLowStockOnly;
  final String sortBy; // 'critical', 'quantity', 'code', 'bay', 'name'
  final String sortOrder; // 'asc' or 'desc'
  final int page;
  final bool hasMore;
  final List<GroupModel> groups;
  final List<LocationModel> locations;
  final String? errorMessage;
  final int totalCount;
  final int totalQuantity;
  final int criticalLowCount;
  final InventorySummary? summary;
  final bool isOfflineSyncing;
  final int pendingOfflineMovesCount;
  final String lastSyncedText;

  const InventoryState({
    this.items = const [],
    this.isLoading = false,
    this.isFetchingMore = false,
    this.searchQuery = '',
    this.selectedGroupId = 'all',
    this.selectedSystemId,
    this.selectedLocationId,
    this.selectedColorId,
    this.isLowStockOnly = false,
    this.sortBy = 'critical',
    this.sortOrder = 'asc',
    this.page = 1,
    this.hasMore = true,
    this.groups = const [],
    this.locations = const [],
    this.errorMessage,
    this.totalCount = 0,
    this.totalQuantity = 0,
    this.criticalLowCount = 0,
    this.summary,
    this.isOfflineSyncing = false,
    this.pendingOfflineMovesCount = 4,
    this.lastSyncedText = '2m ago',
  });

  int get activeAdvancedFilterCount =>
      (selectedSystemId != null ? 1 : 0) +
      (selectedLocationId != null ? 1 : 0) +
      (selectedColorId != null ? 1 : 0);

  InventoryState copyWith({
    List<ItemModel>? items,
    bool? isLoading,
    bool? isFetchingMore,
    String? searchQuery,
    String? selectedGroupId,
    String? selectedSystemId,
    bool clearSystemId = false,
    String? selectedLocationId,
    bool clearLocationId = false,
    String? selectedColorId,
    bool clearColorId = false,
    bool? isLowStockOnly,
    String? sortBy,
    String? sortOrder,
    int? page,
    bool? hasMore,
    List<GroupModel>? groups,
    List<LocationModel>? locations,
    String? errorMessage,
    bool clearError = false,
    int? totalCount,
    int? totalQuantity,
    int? criticalLowCount,
    InventorySummary? summary,
    bool? isOfflineSyncing,
    int? pendingOfflineMovesCount,
    String? lastSyncedText,
  }) {
    return InventoryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedGroupId: selectedGroupId ?? this.selectedGroupId,
      selectedSystemId: clearSystemId ? null : (selectedSystemId ?? this.selectedSystemId),
      selectedLocationId: clearLocationId ? null : (selectedLocationId ?? this.selectedLocationId),
      selectedColorId: clearColorId ? null : (selectedColorId ?? this.selectedColorId),
      isLowStockOnly: isLowStockOnly ?? this.isLowStockOnly,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      groups: groups ?? this.groups,
      locations: locations ?? this.locations,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      totalCount: totalCount ?? this.totalCount,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      criticalLowCount: criticalLowCount ?? this.criticalLowCount,
      summary: summary ?? this.summary,
      isOfflineSyncing: isOfflineSyncing ?? this.isOfflineSyncing,
      pendingOfflineMovesCount: pendingOfflineMovesCount ?? this.pendingOfflineMovesCount,
      lastSyncedText: lastSyncedText ?? this.lastSyncedText,
    );
  }
}

class InventoryNotifier extends Notifier<InventoryState> {
  InventoryRepository get _repository => ref.read(inventoryRepositoryProvider);

  @override
  InventoryState build() {
    // Initiate background load
    Future.microtask(() => init());
    return const InventoryState(isLoading: true);
  }

  Future<void> init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future.wait([
      _loadLookups(),
      _fetchItems(page: 1, reset: true),
    ]);
  }

  Future<void> _loadLookups() async {
    try {
      final groups = await _repository.getGroups();
      final locations = await _repository.getLocations();
      final criticalCount = await _repository.getCriticalAlertsCount();
      state = state.copyWith(
        groups: groups,
        locations: locations,
        criticalLowCount: criticalCount,
      );
    } catch (_) {}
  }

  Future<void> _fetchItems({required int page, bool reset = false}) async {
    try {
      final isLowStock = state.isLowStockOnly || state.selectedGroupId == 'critical';
      final effectiveGroup = state.selectedGroupId == 'all' || state.selectedGroupId == 'critical'
          ? null
          : state.selectedGroupId;

      final response = await _repository.getItems(
        page: page,
        limit: 20,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        groupId: effectiveGroup,
        systemId: state.selectedSystemId,
        locationId: state.selectedLocationId,
        colorId: state.selectedColorId,
        lowStock: isLowStock ? true : null,
        sortBy: state.sortBy,
        sortOrder: state.sortOrder,
      );

      final newItems = reset ? response.items : [...state.items, ...response.items];

      // Prefer global summary returned by GET /items; fall back to local counts
      final apiSummary = response.summary;
      final critCount = apiSummary?.lowStockCount ??
          (newItems.where((i) => i.isLowStock).length > 0
              ? newItems.where((i) => i.isLowStock).length
              : state.criticalLowCount);

      state = state.copyWith(
        items: newItems,
        page: page,
        hasMore: page < response.pagination.totalPages,
        totalCount: apiSummary?.totalItems ??
            (response.pagination.total > 0 ? response.pagination.total : newItems.length),
        totalQuantity: apiSummary?.totalQuantity ?? state.totalQuantity,
        criticalLowCount: critCount,
        summary: apiSummary ?? state.summary,
        isLoading: false,
        isFetchingMore: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isFetchingMore: false,
        errorMessage: e.toString(),
      );
    }
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query, isLoading: true);
    _fetchItems(page: 1, reset: true);
  }

  void clearSearch() {
    if (state.searchQuery.isEmpty) return;
    state = state.copyWith(searchQuery: '', isLoading: true);
    _fetchItems(page: 1, reset: true);
  }

  void selectCategory(String? categoryId) {
    final target = categoryId ?? 'all';
    if (state.selectedGroupId == target && !state.isLowStockOnly) return;

    if (target == 'critical') {
      state = state.copyWith(
        selectedGroupId: 'critical',
        isLowStockOnly: true,
        isLoading: true,
      );
    } else {
      state = state.copyWith(
        selectedGroupId: target,
        isLowStockOnly: false,
        isLoading: true,
      );
    }
    _fetchItems(page: 1, reset: true);
  }

  void toggleCriticalLowStock() {
    if (state.isLowStockOnly) {
      selectCategory('all');
    } else {
      selectCategory('critical');
    }
  }

  void setAdvancedFilters({
    String? systemId,
    String? locationId,
    String? colorId,
    String? groupId,
  }) {
    state = state.copyWith(
      selectedSystemId: systemId,
      clearSystemId: systemId == null,
      selectedLocationId: locationId,
      clearLocationId: locationId == null,
      selectedColorId: colorId,
      clearColorId: colorId == null,
      selectedGroupId: groupId ?? 'all',
      isLowStockOnly: false,
      isLoading: true,
    );
    _fetchItems(page: 1, reset: true);
  }

  void clearAdvancedFilters() {
    state = state.copyWith(
      clearSystemId: true,
      clearLocationId: true,
      clearColorId: true,
      selectedGroupId: 'all',
      isLowStockOnly: false,
      isLoading: true,
    );
    _fetchItems(page: 1, reset: true);
  }

  void setSort(String sortBy, {String? sortOrder}) {
    state = state.copyWith(
      sortBy: sortBy,
      sortOrder: sortOrder ?? state.sortOrder,
      isLoading: true,
    );
    _fetchItems(page: 1, reset: true);
  }

  Future<void> loadMore() async {
    if (state.isFetchingMore || !state.hasMore || state.isLoading) return;
    state = state.copyWith(isFetchingMore: true);
    await _fetchItems(page: state.page + 1, reset: false);
  }

  Future<void> refresh() async {
    await Future.wait([
      _loadLookups(),
      _fetchItems(page: 1, reset: true),
    ]);
  }

  Future<void> syncOfflineBuffer() async {
    if (state.isOfflineSyncing) return;
    state = state.copyWith(isOfflineSyncing: true);
    await Future.delayed(const Duration(milliseconds: 1400));
    state = state.copyWith(
      isOfflineSyncing: false,
      pendingOfflineMovesCount: 0,
      lastSyncedText: 'Just now',
    );
  }

  Future<void> deleteItem(String id) async {
    try {
      await _repository.deleteItem(id);
      final updatedList = state.items.where((i) => i.id != id).toList();
      state = state.copyWith(
        items: updatedList,
        totalCount: (state.totalCount - 1).clamp(0, 999999),
        criticalLowCount: updatedList.where((i) => i.isLowStock).length,
      );
    } catch (e) {
      rethrow;
    }
  }

  void addItem(ItemModel item) {
    final updatedList = [item, ...state.items];
    state = state.copyWith(
      items: updatedList,
      totalCount: state.totalCount + 1,
      criticalLowCount: item.isLowStock ? state.criticalLowCount + 1 : state.criticalLowCount,
    );
  }

  void updateItemInList(ItemModel item) {
    final index = state.items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      final updatedList = List<ItemModel>.from(state.items);
      updatedList[index] = item;
      state = state.copyWith(
        items: updatedList,
        criticalLowCount: updatedList.where((i) => i.isLowStock).length,
      );
    } else {
      addItem(item);
    }
  }

  Future<void> executeQuickTransfer({
    required String itemId,
    required String targetLocation,
    required double transferQuantity,
    required String destinationNotes,
  }) async {
    final itemIndex = state.items.indexWhere((i) => i.id == itemId);
    if (itemIndex != -1) {
      final existing = state.items[itemIndex];
      final newQty = (existing.quantity - transferQuantity).clamp(0.0, 999999.0);
      final updated = existing.copyWith(quantity: newQty);

      await _repository.updateItem(itemId, {
        'quantity': newQty,
        'transfer_target': targetLocation,
        'transfer_notes': destinationNotes,
      });

      final updatedList = List<ItemModel>.from(state.items);
      updatedList[itemIndex] = updated;
      state = state.copyWith(items: updatedList);
    }
  }

  Future<void> executeMoveBin({
    required String itemId,
    required String targetBay,
    required String rackShelf,
  }) async {
    final itemIndex = state.items.indexWhere((i) => i.id == itemId);
    if (itemIndex != -1) {
      final existing = state.items[itemIndex];
      final updated = existing.copyWith(
        location: LocationModel(id: 'loc-custom', name: targetBay),
        rackShelf: rackShelf,
      );

      await _repository.updateItem(itemId, {
        'location_name': targetBay,
        'rack_shelf': rackShelf,
      });

      final updatedList = List<ItemModel>.from(state.items);
      updatedList[itemIndex] = updated;
      state = state.copyWith(items: updatedList);
    }
  }

  /// Applies deep-link query filters (e.g. from Dashboard Store Status or Alerts).
  void applyInitialFilters({
    String? search,
    String? systemId,
    String? locationId,
    String? colorId,
    String? groupId,
  }) {
    state = state.copyWith(
      searchQuery: search ?? state.searchQuery,
      selectedSystemId: systemId,
      clearSystemId: systemId == null,
      selectedLocationId: locationId,
      clearLocationId: locationId == null,
      selectedColorId: colorId,
      clearColorId: colorId == null,
      selectedGroupId: groupId ?? 'all',
      isLowStockOnly: false,
      isLoading: true,
    );
    _fetchItems(page: 1, reset: true);
  }

  Future<void> submitQuantityAdjustment({
    required String itemId,
    required String adjustmentType,
    required int value,
    required String reasonCategory,
    required String notes,
  }) async {
    await _repository.createQuantityAdjustment(
      itemId,
      adjustmentType: adjustmentType,
      value: value,
      reasonCategory: reasonCategory,
      notes: notes,
    );
    // Refresh adjustments tab pending count without mutating item stock locally
    ref.read(quantityAdjustmentsProvider.notifier).fetch(silent: true);
  }

  Future<void> executeAdjustStock({
    required String itemId,
    required double newQuantity,
    required String reason,
  }) async {
    await submitQuantityAdjustment(
      itemId: itemId,
      adjustmentType: 'set_exact',
      value: newQuantity.round(),
      reasonCategory: 'physical_count',
      notes: reason.trim().isNotEmpty ? reason.trim() : 'Stock adjustment',
    );
  }
}

final inventoryProvider = NotifierProvider<InventoryNotifier, InventoryState>(() {
  return InventoryNotifier();
});
