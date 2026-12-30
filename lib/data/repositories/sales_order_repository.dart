import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sales_order.dart';
import '../models/sales_order_payload.dart';
import '../mock/mock_data.dart';
import '../../core/network/api_client.dart';

final salesOrderRepositoryProvider = Provider((ref) {
  return SalesOrderRepository(ref.watch(apiClientProvider));
});

/// Typed exception thrown when the backend returns HTTP 409
/// with `code == 'ORDER_MODIFIED_CONFLICT'` during optimistic-locked updates.
class OrderConflictException implements Exception {
  final String message;
  final String code;
  final DateTime? currentUpdatedAt;

  const OrderConflictException({
    required this.message,
    this.code = 'ORDER_MODIFIED_CONFLICT',
    this.currentUpdatedAt,
  });

  @override
  String toString() => message;
}

class SalesOrdersResult {
  final List<SalesOrder> orders;
  final int totalCount;
  final int totalPages;
  final int page;
  final Map<String, int> statusCounts;

  const SalesOrdersResult({
    required this.orders,
    this.totalCount = 0,
    this.totalPages = 1,
    this.page = 1,
    this.statusCounts = const {},
  });
}

class SalesOrderRepository {
  final Dio _dio;

  SalesOrderRepository(this._dio);

  Future<SalesOrdersResult> getOrdersWithMetadata({
    int page = 1,
    int limit = 20,
    String? status,
    String? orderNumber,
    String? customerId,
    String? preparerId,
    String? dateFrom,
    String? dateTo,
  }) async {
    final Map<String, dynamic> query = {
      'page': page,
      'limit': limit,
    };
    if (status != null && status.toLowerCase() != 'all') {
      query['status'] = status.toLowerCase();
    }
    if (orderNumber != null && orderNumber.isNotEmpty) {
      query['orderNumber'] = orderNumber;
    }
    if (customerId != null && customerId != 'all') {
      query['customerId'] = customerId;
    }
    if (preparerId != null && preparerId != 'all') {
      query['preparerId'] = preparerId;
    }
    if (dateFrom != null) query['dateFrom'] = dateFrom;
    if (dateTo != null) query['dateTo'] = dateTo;

    try {
      final response = await _dio.get('/sales-orders', queryParameters: query);
      final data = response.data;
      final rawOrders = (data['salesOrders'] ?? data['orders'] ?? []) as List;
      final orders = rawOrders
          .map((e) => SalesOrder.fromJson(e as Map<String, dynamic>))
          .toList();

      final statusCountsMap = <String, int>{};
      if (data['statusCounts'] is Map) {
        (data['statusCounts'] as Map).forEach((k, v) {
          if (v is num) {
            statusCountsMap[k.toString().toLowerCase()] = v.toInt();
          }
        });
      }

      return SalesOrdersResult(
        orders: orders,
        totalCount: (data['totalCount'] as num?)?.toInt() ?? orders.length,
        totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
        page: (data['page'] as num?)?.toInt() ?? page,
        statusCounts: statusCountsMap,
      );
    } catch (e) {
      // In case of network error or during demo/testing, fallback to enriched MockData
      final filtered = MockData.salesOrders.where((order) {
        if (status != null && status.toLowerCase() != 'all') {
          if (order.status.name.toLowerCase() != status.toLowerCase()) {
            return false;
          }
        }
        if (orderNumber != null && orderNumber.isNotEmpty) {
          final q = orderNumber.toLowerCase();
          final matchesNumber = order.orderNumber.toLowerCase().contains(q);
          final matchesCustomer =
              (order.customerName ?? order.customerId).toLowerCase().contains(q);
          final matchesPO = (order.poNumber ?? '').toLowerCase().contains(q);
          if (!matchesNumber && !matchesCustomer && !matchesPO) return false;
        }
        return true;
      }).toList();

      return SalesOrdersResult(
        orders: filtered,
        totalCount: MockData.salesOrders.length,
        totalPages: 1,
        page: 1,
        statusCounts: {
          'draft': 3,
          'preparation': 24,
          'review': 5,
          'painting': 4,
          'completed': 15,
          'cancelled': 1,
        },
      );
    }
  }

  Future<List<SalesOrder>> getOrders({
    int page = 1,
    int limit = 50,
    String? status,
    String? customerId,
    String? preparerId,
    String? dateFrom,
    String? dateTo,
  }) async {
    final result = await getOrdersWithMetadata(
      page: page,
      limit: limit,
      status: status,
      customerId: customerId,
      preparerId: preparerId,
      dateFrom: dateFrom,
      dateTo: dateTo,
    );
    return result.orders;
  }

  Future<SalesOrder> getOrder(String id) async {
    try {
      final response = await _dio.get('/sales-orders/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('order')) {
        final orderMap = Map<String, dynamic>.from(data['order'] as Map);
        final rawItems = data['items'] as List<dynamic>? ?? [];
        orderMap['items'] = rawItems;
        final rawHistory = data['history'] as List<dynamic>? ?? [];
        orderMap['status_history'] = rawHistory;
        final rawGroupWeights =
            (data['groupWeights'] ?? data['group_weights']) as List<dynamic>? ?? [];
        if (rawGroupWeights.isNotEmpty) {
          orderMap['group_weights'] = rawGroupWeights;
        }
        final rawReferencedBy =
            (data['referencedBy'] ?? data['referenced_by']) as List<dynamic>?;
        if (rawReferencedBy != null) {
          orderMap['referenced_by'] = rawReferencedBy;
        }
        return SalesOrder.fromJson(orderMap);
      }
      return SalesOrder.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      // Find matching mock order or provide rich default matching Stitch mock
      final existing = MockData.salesOrders.firstWhere(
        (o) => o.id == id || o.orderNumber == id,
        orElse: () => MockData.salesOrders.first,
      );
      return existing;
    }
  }

  Future<List<SalesOrderReference>> searchOrders(
    String q, {
    String? excludeId,
    int limit = 20,
  }) async {
    final response = await _dio.get(
      '/sales-orders/search',
      queryParameters: {
        'q': q,
        if (excludeId != null && excludeId.isNotEmpty) 'excludeId': excludeId,
        'limit': limit,
      },
    );
    final data = response.data;
    final List<dynamic> rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map<String, dynamic>) {
      rawList = (data['orders'] ?? data['salesOrders'] ?? data['results'] ?? [])
          as List<dynamic>;
    } else {
      rawList = const [];
    }
    return rawList
        .whereType<Map<String, dynamic>>()
        .map(SalesOrderReference.fromJson)
        .toList();
  }

  Future<void> dismissUpdateBanner(String id) async {
    await _dio.post('/sales-orders/$id/dismiss-update-banner');
  }

  Future<String> createOrder(SalesOrderPayload payload) async {
    final response = await _dio.post('/sales-orders', data: payload.toJson());
    if (response.data is Map<String, dynamic>) {
      final data = response.data as Map<String, dynamic>;
      final id = data['id'] ?? data['order']?['id'] ?? data['orderNumber'];
      if (id != null) return id.toString();
    }
    return payload.orderNumber ?? '';
  }

  Future<void> updateOrder(String id, SalesOrderPayload payload) async {
    await _dio.put('/sales-orders/$id', data: payload.toJson());
  }

  Future<void> updateStatus(
    String id,
    String status, {
    String? cancelReason,
    String? rejectReason,
    String? notes,
    List<Map<String, dynamic>>? items,
    DateTime? expectedUpdatedAt,
    List<Map<String, dynamic>>? groupWeights,
    List<Map<String, dynamic>>? checkedItems,
  }) async {
    final data = <String, dynamic>{
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      if (rejectReason != null) 'rejectReason': rejectReason,
      if (notes != null) 'notes': notes,
      if (items != null) 'items': items,
      if (expectedUpdatedAt != null)
        'expectedUpdatedAt': expectedUpdatedAt.toUtc().toIso8601String(),
      if (groupWeights != null) 'groupWeights': groupWeights,
      if (checkedItems != null) 'checkedItems': checkedItems,
    };
    try {
      await _dio.patch('/sales-orders/$id/status', data: data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        final body = e.response?.data;
        final code = body is Map ? body['code']?.toString() : null;
        if (code == 'ORDER_MODIFIED_CONFLICT' || code == null) {
          final msg = (body is Map ? body['error'] ?? body['message'] : null)
                  ?.toString() ??
              'This order was modified by another user. Reloading latest changes...';
          final updatedAtRaw = body is Map
              ? (body['currentUpdatedAt'] ?? body['updatedAt'] ?? body['updated_at'])
              : null;
          throw OrderConflictException(
            message: msg,
            code: code ?? 'ORDER_MODIFIED_CONFLICT',
            currentUpdatedAt: updatedAtRaw is String
                ? DateTime.tryParse(updatedAtRaw)
                : null,
          );
        }
      }
      rethrow;
    }
  }
}
