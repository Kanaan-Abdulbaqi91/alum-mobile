import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/quantity_adjustment_model.dart';
import '../../data/repositories/inventory_repository.dart';
import 'inventory_provider.dart';

class QuantityAdjustmentsState {
  final List<QuantityAdjustmentRecord> adjustments;
  final int pendingCount;
  final bool isLoading;
  final bool isMutating;
  final String statusFilter; // 'all' | 'pending' | 'approved' | 'rejected' | 'cancelled'
  final String searchQuery;
  final int page;
  final int totalPages;
  final int total;
  final String? error;

  const QuantityAdjustmentsState({
    this.adjustments = const [],
    this.pendingCount = 0,
    this.isLoading = false,
    this.isMutating = false,
    this.statusFilter = 'all',
    this.searchQuery = '',
    this.page = 1,
    this.totalPages = 1,
    this.total = 0,
    this.error,
  });

  QuantityAdjustmentsState copyWith({
    List<QuantityAdjustmentRecord>? adjustments,
    int? pendingCount,
    bool? isLoading,
    bool? isMutating,
    String? statusFilter,
    String? searchQuery,
    int? page,
    int? totalPages,
    int? total,
    String? error,
    bool clearError = false,
  }) {
    return QuantityAdjustmentsState(
      adjustments: adjustments ?? this.adjustments,
      pendingCount: pendingCount ?? this.pendingCount,
      isLoading: isLoading ?? this.isLoading,
      isMutating: isMutating ?? this.isMutating,
      statusFilter: statusFilter ?? this.statusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class QuantityAdjustmentsNotifier extends Notifier<QuantityAdjustmentsState> {
  InventoryRepository get _repo => ref.read(inventoryRepositoryProvider);

  @override
  QuantityAdjustmentsState build() {
    Future.microtask(() => fetch());
    return const QuantityAdjustmentsState(isLoading: true);
  }

  Future<void> fetch({int? page, bool silent = false}) async {
    final targetPage = page ?? state.page;
    if (!silent) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final res = await _repo.getQuantityAdjustments(
        page: targetPage,
        limit: 20,
        status: state.statusFilter,
        search: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );
      state = state.copyWith(
        adjustments: res.adjustments,
        pendingCount: res.pendingCount,
        page: res.page,
        totalPages: res.totalPages,
        total: res.total,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setStatusFilter(String status) {
    if (state.statusFilter == status) return;
    state = state.copyWith(statusFilter: status, page: 1);
    fetch(page: 1);
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query, page: 1);
    fetch(page: 1);
  }

  Future<int?> approve(String adjustmentId, {bool confirmStale = false}) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final newQty = await _repo.approveQuantityAdjustment(
        adjustmentId,
        confirmStale: confirmStale,
      );
      state = state.copyWith(isMutating: false);
      await fetch(silent: true);
      // Refresh live inventory quantities after manager approval
      ref.read(inventoryProvider.notifier).refresh();
      return newQty;
    } catch (e) {
      state = state.copyWith(isMutating: false);
      rethrow;
    }
  }

  Future<void> reject(String adjustmentId, {required String rejectionReason}) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await _repo.rejectQuantityAdjustment(
        adjustmentId,
        rejectionReason: rejectionReason,
      );
      state = state.copyWith(isMutating: false);
      await fetch(silent: true);
    } catch (e) {
      state = state.copyWith(isMutating: false);
      rethrow;
    }
  }

  Future<void> cancel(String adjustmentId) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await _repo.cancelQuantityAdjustment(adjustmentId);
      state = state.copyWith(isMutating: false);
      await fetch(silent: true);
    } catch (e) {
      state = state.copyWith(isMutating: false);
      rethrow;
    }
  }
}

final quantityAdjustmentsProvider =
    NotifierProvider<QuantityAdjustmentsNotifier, QuantityAdjustmentsState>(() {
  return QuantityAdjustmentsNotifier();
});
