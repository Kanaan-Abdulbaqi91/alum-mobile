// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlertItem _$AlertItemFromJson(Map<String, dynamic> json) => AlertItem(
  id: json['id'] as String,
  itemName: json['name_en'] as String? ?? '',
  nameAr: json['name_ar'] as String?,
  nameHe: json['name_he'] as String?,
  itemCode: json['code'] as String? ?? '-',
  quantity: (json['quantity'] as num).toDouble(),
  threshold: (json['low_stock_threshold'] as num?)?.toDouble() ?? 0.0,
  location: json['location_name'] as String? ?? '-',
  system: json['system_name'] as String? ?? '-',
  severity: $enumDecodeNullable(_$AlertSeverityEnumMap, json['severity']),
  reservedQuantity: (json['reserved_quantity'] as num?)?.toDouble(),
  metricWeight: (json['metric_weight'] as num?)?.toDouble(),
  imagePath: json['image_path'] as String?,
);

Map<String, dynamic> _$AlertItemToJson(AlertItem instance) => <String, dynamic>{
  'id': instance.id,
  'name_en': instance.itemName,
  'name_ar': instance.nameAr,
  'name_he': instance.nameHe,
  'code': instance.itemCode,
  'quantity': instance.quantity,
  'low_stock_threshold': instance.threshold,
  'location_name': instance.location,
  'system_name': instance.system,
  'severity': _$AlertSeverityEnumMap[instance.severity],
  'reserved_quantity': instance.reservedQuantity,
  'metric_weight': instance.metricWeight,
  'image_path': instance.imagePath,
};

const _$AlertSeverityEnumMap = {
  AlertSeverity.critical: 'critical',
  AlertSeverity.warning: 'warning',
  AlertSeverity.info: 'info',
};
