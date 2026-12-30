import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/sales_order.dart';
import '../../data/repositories/sales_order_repository.dart';

class SalesOrdersState {
  final List<SalesOrder> orders;
  final bool isLoading;
  final bool hasMore;
  final String? error;
  
  // Filters
  final String status;
  final String customerId;
  final String preparerId;
  final String searchQuery;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int page;
  final int totalCount;
  final Map<String, int> statusCounts;

  SalesOrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.hasMore = true,
    this.error,
    this.status = 'All',
    this.customerId = 'all',
    this.preparerId = 'all',
    this.searchQuery = '',
    this.dateFrom,
    this.dateTo,
    this.page = 1,
    this.totalCount = 0,
    this.statusCounts = const {
      'all': 42,
      'draft': 3,
      'preparation': 24,
      'review': 5,
      'painting': 4,
      'completed': 15,
      'cancelled': 1,
    },
  });

  SalesOrdersState copyWith({
    List<SalesOrder>? orders,
    bool? isLoading,
    bool? hasMore,
    String? error,
    String? status,
    String? customerId,
    String? preparerId,
    String? searchQuery,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? page,
    int? totalCount,
    Map<String, int>? statusCounts,
  }) {
    return SalesOrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      error: error,
      status: status ?? this.status,
      customerId: customerId ?? this.customerId,
      preparerId: preparerId ?? this.preparerId,
      searchQuery: searchQuery ?? this.searchQuery,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      page: page ?? this.page,
      totalCount: totalCount ?? this.totalCount,
      statusCounts: statusCounts ?? this.statusCounts,
    );
  }
}

class SalesOrdersNotifier extends Notifier<SalesOrdersState> {
  SalesOrderRepository get repo => ref.read(salesOrderRepositoryProvider);

  @override
  SalesOrdersState build() {
    Future.microtask(() => fetchOrders());
    return SalesOrdersState();
  }

  Future<void> fetchOrders({bool refresh = false}) async {
    if (state.isLoading) return;
    if (refresh) {
      state = state.copyWith(page: 1, hasMore: true, orders: [], error: null);
    }
    if (!state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await repo.getOrdersWithMetadata(
        page: state.page,
        limit: 20,
        status: state.status,
        orderNumber: state.searchQuery,
        customerId: state.customerId,
        preparerId: state.preparerId,
        dateFrom: state.dateFrom?.toIso8601String(),
        dateTo: state.dateTo?.toIso8601String(),
      );

      final combinedCounts = Map<String, int>.from(state.statusCounts);
      result.statusCounts.forEach((k, v) {
        combinedCounts[k] = v;
      });
      combinedCounts['all'] = result.totalCount;

      state = state.copyWith(
        isLoading: false,
        orders: refresh ? result.orders : [...state.orders, ...result.orders],
        hasMore: result.orders.length == 20,
        page: state.page + 1,
        totalCount: result.totalCount,
        statusCounts: combinedCounts,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateFilters({
    String? status,
    String? customerId,
    String? preparerId,
    String? searchQuery,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) {
    state = state.copyWith(
      status: status,
      customerId: customerId,
      preparerId: preparerId,
      searchQuery: searchQuery,
      dateFrom: dateFrom,
      dateTo: dateTo,
      page: 1,
      hasMore: true,
      orders: [],
    );
    fetchOrders();
  }

  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    state = state.copyWith(
      searchQuery: query,
      page: 1,
      hasMore: true,
      orders: [],
    );
    fetchOrders();
  }

  void updateLocalOrder(SalesOrder updatedOrder) {
    final updatedList = state.orders.map((o) {
      return o.id == updatedOrder.id ? updatedOrder : o;
    }).toList();
    state = state.copyWith(orders: updatedList);
  }

  void updateOrderLocal(String id, SalesOrder updatedOrder) {
    updateLocalOrder(updatedOrder);
  }
}

final salesOrdersNotifierProvider =
    NotifierProvider<SalesOrdersNotifier, SalesOrdersState>(() {
  return SalesOrdersNotifier();
});

final salesOrderDetailProvider =
    FutureProvider.family<SalesOrder, String>((ref, id) async {
  final repo = ref.read(salesOrderRepositoryProvider);
  return await repo.getOrder(id);
});
