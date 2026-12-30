import 'dart:math' as math;
import 'package:json_annotation/json_annotation.dart';

part 'alert_item.g.dart';

enum AlertSeverity { critical, warning, info }

@JsonSerializable()
class AlertItem {
  final String id;
  @JsonKey(name: 'name_en', defaultValue: '')
  final String itemName;
  @JsonKey(name: 'name_ar')
  final String? nameAr;
  @JsonKey(name: 'name_he')
  final String? nameHe;
  @JsonKey(name: 'code', defaultValue: '-')
  final String itemCode;
  final double quantity;
  @JsonKey(name: 'low_stock_threshold', defaultValue: 0.0)
  final double threshold;
  @JsonKey(name: 'location_name', defaultValue: '-')
  final String location;
  @JsonKey(name: 'system_name', defaultValue: '-')
  final String system;
  final AlertSeverity? severity;
  @JsonKey(name: 'reserved_quantity')
  final double? reservedQuantity;
  @JsonKey(name: 'metric_weight')
  final double? metricWeight;
  @JsonKey(name: 'image_path')
  final String? imagePath;

  const AlertItem({
    required this.id,
    required this.itemName,
    this.nameAr,
    this.nameHe,
    required this.itemCode,
    required this.quantity,
    required this.threshold,
    required this.location,
    required this.system,
    this.severity,
    this.reservedQuantity,
    this.metricWeight,
    this.imagePath,
  });

  /// Minimum replenishment quantity needed to reach threshold (at least 1).
  int get deficit => math.max(1, (threshold - quantity).ceil());

  bool get isCritical =>
      severity == AlertSeverity.critical ||
      quantity <= 0 ||
      (threshold > 0 && quantity < threshold * 0.5);

  String localizedName(String languageCode) {
    if (languageCode == 'ar' && nameAr != null && nameAr!.trim().isNotEmpty) {
      return nameAr!;
    }
    if (languageCode == 'he' && nameHe != null && nameHe!.trim().isNotEmpty) {
      return nameHe!;
    }
    if (itemName.trim().isNotEmpty) {
      return itemName;
    }
    return itemCode;
  }

  factory AlertItem.fromJson(Map<String, dynamic> json) {
    double parseDbl(dynamic v, [double fallback = 0.0]) {
      if (v == null) return fallback;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? fallback;
      return fallback;
    }

    double? parseNullableDbl(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    AlertSeverity? parseSeverity(dynamic s) {
      if (s == null) return null;
      final str = s.toString().toLowerCase();
      if (str.contains('crit')) return AlertSeverity.critical;
      if (str.contains('warn')) return AlertSeverity.warning;
      if (str.contains('info')) return AlertSeverity.info;
      return null;
    }

    final en = json['name_en'] ?? json['itemName'] ?? json['name'] ?? '';
    final ar = json['name_ar'] ?? json['nameAr'];
    final he = json['name_he'] ?? json['nameHe'];

    return AlertItem(
      id: json['id']?.toString() ?? '',
      itemName: en.toString(),
      nameAr: ar?.toString(),
      nameHe: he?.toString(),
      itemCode: (json['code'] ?? json['item_code'] ?? json['itemCode'] ?? '-').toString(),
      quantity: parseDbl(json['quantity'] ?? json['current_quantity']),
      threshold: parseDbl(json['low_stock_threshold'] ?? json['threshold']),
      location: (json['location_name'] ?? json['location'] ?? '-').toString(),
      system: (json['system_name'] ?? json['system'] ?? '-').toString(),
      severity: parseSeverity(json['severity']),
      reservedQuantity: parseNullableDbl(json['reserved_quantity'] ?? json['reservedQuantity']),
      metricWeight: parseNullableDbl(json['metric_weight'] ?? json['metricWeight']),
      imagePath: (json['image_path'] ?? json['imagePath'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final map = _$AlertItemToJson(this);
    map['reserved_quantity'] = reservedQuantity;
    map['metric_weight'] = metricWeight;
    map['image_path'] = imagePath;
    return map;
  }
}
