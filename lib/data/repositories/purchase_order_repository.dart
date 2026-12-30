import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/purchase_order.dart';
import '../mock/mock_data.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final purchaseOrderRepositoryProvider = Provider((ref) {
  return PurchaseOrderRepository(ref.watch(apiClientProvider));
});

class PurchaseOrderRepository {
  final Dio _dio;

  PurchaseOrderRepository(this._dio);

  Future<List<PurchaseOrder>> getOrders({
    int page = 1,
    int limit = 50,
    String? status,
    String? q,
    String? supplierId,
    String? responsibleUserId,
    String? dateFrom,
    String? dateTo,
  }) async {
    final Map<String, dynamic> query = {
      'page': page,
      'limit': limit,
    };
    if (status != null && status != 'All' && status.toLowerCase() != 'all') {
      query['status'] = status.toLowerCase();
    }
    if (q != null && q.isNotEmpty) query['q'] = q;
    if (supplierId != null && supplierId.isNotEmpty) query['supplierId'] = supplierId;
    if (responsibleUserId != null && responsibleUserId.isNotEmpty) {
      query['responsibleUserId'] = responsibleUserId;
    }
    if (dateFrom != null && dateFrom.isNotEmpty) query['dateFrom'] = dateFrom;
    if (dateTo != null && dateTo.isNotEmpty) query['dateTo'] = dateTo;

    try {
      final response = await _dio.get('/purchase-orders', queryParameters: query);
      final orders = (response.data['purchaseOrders'] ?? response.data['orders'] ?? []) as List;
      return orders.map((e) => PurchaseOrder.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return MockData.purchaseOrders.where((order) {
        if (status != null && status.toLowerCase() != 'all') {
          final s = status.toLowerCase().replaceAll(' ', '_');
          if (s == 'in_review') {
            if (order.status != PurchaseOrderStatus.inReview &&
                order.status != PurchaseOrderStatus.submitted) {
              return false;
            }
          } else if (order.status.name.toLowerCase() != s) {
            return false;
          }
        }
        if (q != null && q.isNotEmpty) {
          final queryLower = q.toLowerCase();
          final matchesNumber = order.poNumber.toLowerCase().contains(queryLower);
          final matchesSupplier = (order.supplierName ?? order.supplierId).toLowerCase().contains(queryLower);
          if (!matchesNumber && !matchesSupplier) return false;
        }
        if (supplierId != null && supplierId.isNotEmpty) {
          if (order.supplierId != supplierId) return false;
        }
        if (responsibleUserId != null && responsibleUserId.isNotEmpty) {
          if (order.responsibleUserId != responsibleUserId) return false;
        }
        if (dateFrom != null && dateFrom.isNotEmpty) {
          final fromDt = DateTime.tryParse(dateFrom);
          if (fromDt != null &&
              order.expectedArrivalDate != null &&
              order.expectedArrivalDate!.isBefore(fromDt)) {
            return false;
          }
        }
        if (dateTo != null && dateTo.isNotEmpty) {
          final toDt = DateTime.tryParse(dateTo);
          if (toDt != null &&
              order.expectedArrivalDate != null &&
              order.expectedArrivalDate!.isAfter(toDt.add(const Duration(days: 1)))) {
            return false;
          }
        }
        return true;
      }).toList();
    }
  }

  Future<PurchaseOrder> getOrder(String id) async {
    final mockMatch = MockData.purchaseOrders.where((p) => p.id == id || p.poNumber == id).firstOrNull;

    try {
      final futures = await Future.wait([
        _dio.get('/purchase-orders/$id'),
        _dio.get('/purchase-orders/$id/delivery-notes'),
      ]);

      final orderResponse = futures[0].data;
      final dnResponse = futures[1].data;

      if (orderResponse is Map && orderResponse.containsKey('order')) {
        final orderMap = Map<String, dynamic>.from(orderResponse['order']);
        final rawItems = orderResponse['items'] as List<dynamic>? ?? [];
        orderMap['items'] = rawItems.map((i) {
          final itemMap = Map<String, dynamic>.from(i);
          double parseDouble(dynamic val) {
            if (val == null) return 0.0;
            if (val is num) return val.toDouble();
            if (val is String) return double.tryParse(val) ?? 0.0;
            return 0.0;
          }

          if (itemMap.containsKey('quantity')) itemMap['quantity'] = parseDouble(itemMap['quantity']);
          if (itemMap.containsKey('weight_per_unit')) {
            itemMap['weight_per_unit'] = parseDouble(itemMap['weight_per_unit']);
          }
          if (itemMap.containsKey('received_quantity')) {
            itemMap['received_quantity'] = parseDouble(itemMap['received_quantity']);
          }

          final resolvedCode = itemMap['code'] ?? itemMap['item_code'] ?? '';
          final resolvedImagePath = itemMap['image_path'] ?? itemMap['item_image_path'];
          final resolvedLocationName = itemMap['location_name'] ?? itemMap['item_location_name'] ?? '';
          final rawAvail = itemMap['available_qty'] ?? itemMap['item_available_qty'];

          itemMap['code'] = resolvedCode.toString();
          if (resolvedImagePath != null) itemMap['image_path'] = resolvedImagePath.toString();
          itemMap['location_name'] = resolvedLocationName.toString();
          if (rawAvail != null) {
            itemMap['available_qty'] = parseDouble(rawAvail);
          }

          if (!itemMap.containsKey('item') || itemMap['item'] == null) {
            itemMap['item'] = {
              'id': itemMap['item_id'] ?? '',
              'code': resolvedCode,
              'number': itemMap['item_number'] ?? '',
              'nameEn': itemMap['item_name_en'] ?? '',
              'nameAr': itemMap['item_name_ar'] ?? '',
              'nameHe': itemMap['item_name_he'] ?? '',
              'system': itemMap['system_name'] ?? '',
              'location': resolvedLocationName,
              'color': itemMap['color_name'] ?? '',
              'group': itemMap['group_name'] ?? '',
              'height': parseDouble(itemMap['height']),
              'quantity': parseDouble(itemMap['quantity']),
              'lowStockThreshold': parseDouble(itemMap['low_stock_threshold']),
              'imagePath': resolvedImagePath,
            };
          }
          return itemMap;
        }).toList();
        final rawHistory = orderResponse['history'] as List<dynamic>? ?? [];
        orderMap['status_history'] = rawHistory.map((h) {
          final hMap = Map<String, dynamic>.from(h);
          hMap['user'] = hMap['changed_by_name'] ?? hMap['user'] ?? 'Unknown';
          hMap['date'] = hMap['created_at'] ?? hMap['date'];
          return hMap;
        }).toList();
        orderMap['delivery_notes'] = dnResponse['deliveryNotes'] ?? [];
        return PurchaseOrder.fromJson(orderMap);
      }

      return PurchaseOrder.fromJson(orderResponse);
    } catch (_) {
      if (mockMatch != null) {
        return mockMatch;
      }
      return MockData.purchaseOrders.first;
    }
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/purchase-orders', data: data);
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return const {};
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> updateOrder(String id, Map<String, dynamic> data) async {
    try {
      await _dio.put('/purchase-orders/$id', data: data);
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Transitions PO status via `PATCH /api/purchase-orders/:id/status`.
  Future<void> updateStatus(
    String id,
    String status, {
    String? notes,
    String? cancelReason,
  }) async {
    try {
      await _dio.patch('/purchase-orders/$id/status', data: {
        'status': status,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        if (cancelReason != null && cancelReason.trim().isNotEmpty)
          'cancelReason': cancelReason.trim(),
      });
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Records a real delivery note intake via `POST /api/purchase-orders/:id/delivery-notes`.
  /// Each item entry must be `{'poItemId': '<uuid>', 'receivedQty': <number>}`.
  Future<Map<String, dynamic>> receiveOrder(
    String id,
    List<Map<String, dynamic>> items, {
    String? notes,
  }) async {
    try {
      final response = await _dio.post('/purchase-orders/$id/delivery-notes', data: {
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'items': items,
      });
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      return const {};
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Streams official Purchase Order PDF from `GET /api/purchase-orders/:id/pdf`.
  Future<Uint8List> downloadPdfBytes(String id) async {
    try {
      final response = await _dio.get<List<int>>(
        '/purchase-orders/$id/pdf',
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Fetches last supplier used for an item (`GET /api/items/:id/last-supplier`).
  Future<String?> getLastSupplierIdForItem(String itemId) async {
    try {
      final response = await _dio.get('/items/$itemId/last-supplier');
      final data = response.data;
      if (data is Map) {
        final supplier = data['supplier'];
        if (supplier is Map && supplier['id'] != null) {
          return supplier['id'].toString();
        }
        if (data['supplierId'] != null) {
          return data['supplierId'].toString();
        }
      }
    } catch (_) {}
    return null;
  }
}
