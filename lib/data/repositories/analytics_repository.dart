import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';

final analyticsRepositoryProvider = Provider((ref) {
  return AnalyticsRepository(ref.watch(apiClientProvider));
});

int _parseInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? fallback;
  return fallback;
}

double _parseDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

class TopColorStat {
  final String id;
  final String name;
  final String? hexCode;
  final int totalQuantity;
  final int itemCount;

  const TopColorStat({
    required this.id,
    required this.name,
    this.hexCode,
    required this.totalQuantity,
    this.itemCount = 0,
  });

  factory TopColorStat.fromJson(Map<String, dynamic> json) {
    return TopColorStat(
      id: (json['id'] ?? json['color_id'] ?? json['colorId'] ?? '').toString(),
      name: (json['name'] ?? json['color_name'] ?? json['colorName'] ?? 'Unknown').toString(),
      hexCode: (json['hex_code'] ?? json['hexCode'] ?? json['hex'])?.toString(),
      totalQuantity: _parseInt(json['total_quantity'] ?? json['totalQuantity'] ?? json['quantity']),
      itemCount: _parseInt(json['item_count'] ?? json['itemCount'] ?? json['count']),
    );
  }
}

class TopLocationStat {
  final String id;
  final String name;
  final int totalQuantity;
  final int itemCount;
  final double sharePercent;

  const TopLocationStat({
    required this.id,
    required this.name,
    required this.totalQuantity,
    this.itemCount = 0,
    required this.sharePercent,
  });

  factory TopLocationStat.fromJson(Map<String, dynamic> json) {
    return TopLocationStat(
      id: (json['id'] ?? json['location_id'] ?? json['locationId'] ?? '').toString(),
      name: (json['name'] ?? json['location_name'] ?? json['locationName'] ?? 'Unknown').toString(),
      totalQuantity: _parseInt(json['total_quantity'] ?? json['totalQuantity'] ?? json['quantity']),
      itemCount: _parseInt(json['item_count'] ?? json['itemCount'] ?? json['count']),
      sharePercent: _parseDouble(json['share_percent'] ?? json['sharePercent'] ?? json['percent']),
    );
  }
}

class StoreStatusData {
  final int totalStock;
  final List<TopColorStat> topColors;
  final List<TopLocationStat> topLocations;

  const StoreStatusData({
    this.totalStock = 0,
    this.topColors = const [],
    this.topLocations = const [],
  });

  factory StoreStatusData.fromJson(Map<String, dynamic> json) {
    final rawColors = (json['topColors'] ?? json['top_colors'] ?? json['byColor'] ?? []) as List;
    final rawLocations =
        (json['topLocations'] ?? json['top_locations'] ?? json['byLocation'] ?? []) as List;

    return StoreStatusData(
      totalStock: _parseInt(json['totalStock'] ?? json['total_stock']),
      topColors: rawColors
          .whereType<Map>()
          .map((e) => TopColorStat.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      topLocations: rawLocations
          .whereType<Map>()
          .map((e) => TopLocationStat.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class RecentActivityItem {
  final String id;
  final String entityType; // 'sales_order' | 'purchase_order'
  final String entityId;
  final String referenceNumber;
  final String status;
  final String actorName;
  final String? notes;
  final DateTime createdAt;

  const RecentActivityItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.referenceNumber,
    required this.status,
    required this.actorName,
    this.notes,
    required this.createdAt,
  });

  bool get isSalesOrder =>
      entityType.toLowerCase().contains('sales') || entityType.toLowerCase() == 'so';
  bool get isPurchaseOrder =>
      entityType.toLowerCase().contains('purchase') || entityType.toLowerCase() == 'po';

  String get actorInitials {
    final trimmed = actorName.trim();
    if (trimmed.isEmpty) return 'SY';
    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  factory RecentActivityItem.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['created_at'] ?? json['createdAt'] ?? json['timestamp'];
    return RecentActivityItem(
      id: (json['id'] ?? '').toString(),
      entityType: (json['entity_type'] ?? json['entityType'] ?? json['type'] ?? 'sales_order')
          .toString(),
      entityId: (json['entity_id'] ?? json['entityId'] ?? json['order_id'] ?? json['orderId'] ?? '')
          .toString(),
      referenceNumber: (json['reference_number'] ??
              json['referenceNumber'] ??
              json['order_number'] ??
              json['orderNumber'] ??
              json['po_number'] ??
              '')
          .toString(),
      status: (json['status'] ?? json['new_status'] ?? json['action'] ?? '').toString(),
      actorName: (json['actor_name'] ??
              json['actorName'] ??
              json['changed_by_name'] ??
              json['user_name'] ??
              json['userName'] ??
              'System')
          .toString(),
      notes: (json['notes'] ?? json['message'])?.toString(),
      createdAt: createdRaw != null
          ? (DateTime.tryParse(createdRaw.toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class RecentActivityResponse {
  final List<RecentActivityItem> activities;

  const RecentActivityResponse({this.activities = const []});

  factory RecentActivityResponse.fromJson(dynamic data) {
    final List rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = (data['activities'] ?? data['items'] ?? data['data'] ?? []) as List;
    } else {
      rawList = const [];
    }
    return RecentActivityResponse(
      activities: rawList
          .whereType<Map>()
          .map((e) => RecentActivityItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class AnalyticsRepository {
  final Dio _dio;

  AnalyticsRepository(this._dio);

  Future<Map<String, dynamic>> getSummary() async {
    final response = await _dio.get('/analytics/summary');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> getDistribution() async {
    final response = await _dio.get('/analytics/distribution');
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<StoreStatusData> getStoreStatus() async {
    final response = await _dio.get('/analytics/store-status');
    final data = response.data;
    if (data is Map) {
      return StoreStatusData.fromJson(Map<String, dynamic>.from(data));
    }
    return const StoreStatusData();
  }

  Future<RecentActivityResponse> getRecentActivity({int limit = 10}) async {
    final response = await _dio.get(
      '/analytics/recent-activity',
      queryParameters: {'limit': limit},
    );
    return RecentActivityResponse.fromJson(response.data);
  }
}
