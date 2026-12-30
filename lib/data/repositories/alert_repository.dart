import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alert_item.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final alertRepositoryProvider = Provider((ref) {
  return AlertRepository(ref.watch(apiClientProvider));
});

/// Low-stock inventory alerts repository matching backend `GET /api/alerts`.
/// Note: Low-stock alerts resolve automatically when stock is replenished via PO intake;
/// there is no `/alerts/:id/resolve` endpoint on the backend.
class AlertRepository {
  final Dio _dio;

  AlertRepository(this._dio);

  Future<List<AlertItem>> getAlerts({
    int page = 1,
    int limit = 50,
    String? severity,
    String? locationId,
    String? query,
  }) async {
    try {
      final Map<String, dynamic> params = {
        'page': page,
        'limit': limit,
        if (severity != null && severity.isNotEmpty) 'severity': severity,
        if (locationId != null && locationId.isNotEmpty) 'locationId': locationId,
        if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      };
      final response = await _dio.get('/alerts', queryParameters: params);
      final data = response.data;
      final alerts = (data is Map ? (data['alerts'] ?? data['data'] ?? data['items'] ?? []) : data) as List;
      return alerts.map((e) => AlertItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<Map<String, dynamic>> getAlertsSummary({
    String? severity,
    String? locationId,
    String? query,
  }) async {
    try {
      final response = await _dio.get(
        '/alerts',
        queryParameters: {
          if (severity != null && severity.isNotEmpty) 'severity': severity,
          if (locationId != null && locationId.isNotEmpty) 'locationId': locationId,
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
        },
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final alertsRaw = (data['alerts'] ?? data['data'] ?? []) as List;
        final items = alertsRaw.map((e) => AlertItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
        return {
          'alerts': items,
          'totalCount': data['totalCount'] ?? items.length,
          'criticalCount': data['criticalCount'] ??
              items.where((a) => a.severity == AlertSeverity.critical).length,
          'warningCount': data['warningCount'] ??
              items.where((a) => a.severity == AlertSeverity.warning).length,
        };
      }
    } catch (_) {}
    return const {'alerts': <AlertItem>[], 'totalCount': 0, 'criticalCount': 0, 'warningCount': 0};
  }
}
