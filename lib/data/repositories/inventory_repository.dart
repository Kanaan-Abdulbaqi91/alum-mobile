import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory_item.dart';
import '../../core/network/api_client.dart';

final inventoryRepositoryProvider = Provider((ref) {
  return InventoryRepository(ref.watch(apiClientProvider));
});

class InventoryRepository {
  final Dio _dio;

  InventoryRepository(this._dio);

  Future<List<InventoryItem>> getItems({int page = 1, int limit = 50}) async {
    final response = await _dio.get('/items', queryParameters: {
      'page': page,
      'limit': limit,
    });
    final data = response.data;
    List itemsList = [];
    if (data is Map<String, dynamic>) {
      if (data['items'] is List) {
        itemsList = data['items'] as List;
      } else if (data['data'] is List) {
        itemsList = data['data'] as List;
      }
    } else if (data is List) {
      itemsList = data;
    }
    return itemsList
        .whereType<Map<String, dynamic>>()
        .map((e) => InventoryItem.fromJson(e))
        .toList();
  }

  Future<InventoryItem> getItem(String id) async {
    final response = await _dio.get('/items/$id');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final itemData = data['item'] ?? data;
      return InventoryItem.fromJson(itemData as Map<String, dynamic>);
    }
    return InventoryItem(id: id);
  }

  Future<List<InventoryItem>> searchItems(String query) async {
    try {
      final response = await _dio.get('/items/search', queryParameters: {'q': query});
      final data = response.data;
      List itemsList = [];
      if (data is Map<String, dynamic>) {
        if (data['items'] is List) {
          itemsList = data['items'] as List;
        } else if (data['data'] is List) {
          itemsList = data['data'] as List;
        }
      } else if (data is List) {
        itemsList = data;
      }
      return itemsList
          .whereType<Map<String, dynamic>>()
          .map((e) => InventoryItem.fromJson(e))
          .toList();
    } catch (_) {
      try {
        final all = await getItems(limit: 100);
        if (query.trim().isEmpty) return all;
        final q = query.toLowerCase().trim();
        return all.where((item) {
          return item.nameEn.toLowerCase().contains(q) ||
              item.nameAr.toLowerCase().contains(q) ||
              item.nameHe.toLowerCase().contains(q) ||
              item.code.toLowerCase().contains(q) ||
              item.system.toLowerCase().contains(q) ||
              item.location.toLowerCase().contains(q);
        }).toList();
      } catch (_) {
        return [];
      }
    }
  }

  Future<void> createItem(Map<String, dynamic> data) async {
    await _dio.post('/items', data: data);
  }

  Future<void> updateItem(String id, Map<String, dynamic> data) async {
    await _dio.patch('/items/$id', data: data);
  }

  Future<void> deleteItem(String id) async {
    await _dio.delete('/items/$id');
  }
}
