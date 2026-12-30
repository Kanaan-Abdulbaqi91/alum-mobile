import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../../features/lookups/data/models/lookup_item.dart';
import '../models/color_lookup.dart';

final lookupRepositoryProvider = Provider<LookupRepository>((ref) {
  return LookupRepository(ref.watch(apiClientProvider));
});

class LookupRepository {
  final Dio _dio;

  LookupRepository(this._dio);

  Future<List<LookupItem>> list(LookupTable table) async {
    try {
      final response = await _dio.get('/lookups/${table.apiSegment}');
      final data = response.data;
      final rawList = data is Map
          ? (data[table.apiSegment] ?? data['rows'] ?? data['data'] ?? []) as List
          : (data is List ? data : const []);
      return rawList
          .whereType<Map>()
          .map((e) => LookupItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<LookupItem>> search(LookupTable table, String query) async {
    try {
      final response = await _dio.get(
        '/lookups/${table.apiSegment}/search',
        queryParameters: {'q': query.trim()},
      );
      final data = response.data;
      final rawList = data is Map
          ? (data[table.apiSegment] ?? data['rows'] ?? data['results'] ?? []) as List
          : (data is List ? data : const []);
      return rawList
          .whereType<Map>()
          .map((e) => LookupItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<LookupItem> create(
    LookupTable table, {
    required String name,
    String? unitOfMeasurement,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name.trim(),
        if (table.hasUom && unitOfMeasurement != null && unitOfMeasurement.trim().isNotEmpty)
          'unitOfMeasurement': unitOfMeasurement.trim(),
      };
      final response = await _dio.post('/lookups/${table.apiSegment}', data: body);
      final data = response.data;
      if (data is Map) {
        final rawRow = data['row'] ?? data[table.singularKey] ?? data;
        if (rawRow is Map) {
          return LookupItem.fromJson(Map<String, dynamic>.from(rawRow));
        }
      }
      throw const AppApiException(message: 'Unexpected response while creating lookup.');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<LookupItem> update(
    LookupTable table,
    String id, {
    String? name,
    String? unitOfMeasurement,
  }) async {
    try {
      final body = <String, dynamic>{
        if (name != null) 'name': name.trim(),
        if (table.hasUom && unitOfMeasurement != null)
          'unitOfMeasurement': unitOfMeasurement.trim(),
      };
      final response = await _dio.patch('/lookups/${table.apiSegment}/$id', data: body);
      final data = response.data;
      if (data is Map) {
        final rawRow = data['row'] ?? data[table.singularKey] ?? data;
        if (rawRow is Map) {
          return LookupItem.fromJson(Map<String, dynamic>.from(rawRow));
        }
      }
      throw const AppApiException(message: 'Unexpected response while updating lookup.');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> delete(LookupTable table, String id) async {
    try {
      await _dio.delete('/lookups/${table.apiSegment}/$id');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Backwards-compatible wrapper used by existing sales_orders/colors_provider.dart.
  Future<List<ColorLookup>> getColors() async {
    final items = await list(LookupTable.colors);
    return items.map((i) => ColorLookup(id: i.id, name: i.name)).toList();
  }
}
