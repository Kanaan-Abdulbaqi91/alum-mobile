import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/purchase_order.dart';
import '../../data/repositories/purchase_order_repository.dart';

class PurchaseOrdersState {
  final List<PurchaseOrder> orders;
  final bool isLoading;
  final bool hasMore;
  final String? error;

  // Filters
  final String status;
  final String q;
  final String? supplierId;
  final String? supplierName;
  final String? responsibleUserId;
  final String? responsibleUserName;
  final String? dateFrom;
  final String? dateTo;
  final int page;

  const PurchaseOrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.status = 'All',
    this.q = '',
    this.supplierId,
    this.supplierName,
    this.responsibleUserId,
    this.responsibleUserName,
    this.dateFrom,
    this.dateTo,
    this.page = 1,
  });

  int get activeFilterCount {
    var count = 0;
    if (supplierId != null && supplierId!.isNotEmpty) count++;
    if (responsibleUserId != null && responsibleUserId!.isNotEmpty) count++;
    if ((dateFrom != null && dateFrom!.isNotEmpty) ||
        (dateTo != null && dateTo!.isNotEmpty)) {
      count++;
    }
    return count;
  }

  PurchaseOrdersState copyWith({
    List<PurchaseOrder>? orders,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? status,
    String? q,
    String? supplierId,
    String? supplierName,
    String? responsibleUserId,
    String? responsibleUserName,
    String? dateFrom,
    String? dateTo,
    bool clearSupplier = false,
    bool clearResponsibleUser = false,
    bool clearDateRange = false,
    int? page,
  }) {
    return PurchaseOrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      status: status ?? this.status,
      q: q ?? this.q,
      supplierId: clearSupplier ? null : (supplierId ?? this.supplierId),
      supplierName: clearSupplier ? null : (supplierName ?? this.supplierName),
      responsibleUserId: clearResponsibleUser
          ? null
          : (responsibleUserId ?? this.responsibleUserId),
      responsibleUserName: clearResponsibleUser
          ? null
          : (responsibleUserName ?? this.responsibleUserName),
      dateFrom: clearDateRange ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateRange ? null : (dateTo ?? this.dateTo),
      page: page ?? this.page,
    );
  }
}

class PurchaseOrdersNotifier extends Notifier<PurchaseOrdersState> {
  PurchaseOrderRepository get repo => ref.read(purchaseOrderRepositoryProvider);

  @override
  PurchaseOrdersState build() {
    Future.microtask(() => fetchOrders());
    return const PurchaseOrdersState();
  }

  Future<void> fetchOrders({bool refresh = false}) async {
    if (state.isLoading) return;
    if (refresh) {
      state = state.copyWith(page: 1, hasMore: true, orders: [], error: null);
    }
    if (!state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final newOrders = await repo.getOrders(
        page: state.page,
        limit: 20,
        status: state.status,
        q: state.q,
        supplierId: state.supplierId,
        responsibleUserId: state.responsibleUserId,
        dateFrom: state.dateFrom,
        dateTo: state.dateTo,
      );

      state = state.copyWith(
        isLoading: false,
        orders: refresh ? newOrders : [...state.orders, ...newOrders],
        hasMore: newOrders.length == 20,
        page: state.page + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateFilters({
    String? status,
    String? q,
    String? supplierId,
    String? supplierName,
    String? responsibleUserId,
    String? responsibleUserName,
    String? dateFrom,
    String? dateTo,
    bool clearSupplier = false,
    bool clearResponsibleUser = false,
    bool clearDateRange = false,
  }) {
    state = state.copyWith(
      status: status,
      q: q,
      supplierId: supplierId,
      supplierName: supplierName,
      responsibleUserId: responsibleUserId,
      responsibleUserName: responsibleUserName,
      dateFrom: dateFrom,
      dateTo: dateTo,
      clearSupplier: clearSupplier,
      clearResponsibleUser: clearResponsibleUser,
      clearDateRange: clearDateRange,
      page: 1,
      hasMore: true,
      orders: [],
    );
    fetchOrders();
  }

  void clearAdvancedFilters() {
    updateFilters(
      clearSupplier: true,
      clearResponsibleUser: true,
      clearDateRange: true,
    );
  }
}

final purchaseOrdersNotifierProvider =
    NotifierProvider<PurchaseOrdersNotifier, PurchaseOrdersState>(() {
  return PurchaseOrdersNotifier();
});

final purchaseOrderDetailProvider =
    FutureProvider.family<PurchaseOrder, String>((ref, id) async {
  final repo = ref.read(purchaseOrderRepositoryProvider);
  return await repo.getOrder(id);
});
