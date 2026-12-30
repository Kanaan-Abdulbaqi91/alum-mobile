// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemModel _$ItemModelFromJson(Map<String, dynamic> json) => ItemModel(
  id: json['id'] as String,
  code: json['code'] as String?,
  number: json['number'] as String?,
  nameEn: json['name_en'] as String?,
  nameHe: json['name_he'] as String?,
  nameAr: json['name_ar'] as String?,
  imagePath: json['image_path'] as String?,
  system: ItemModel._parseSystem(json['system']),
  location: ItemModel._parseLocation(json['location']),
  color: ItemModel._parseColor(json['color']),
  group: ItemModel._parseGroup(json['group']),
  height: _parseDouble(json['height']),
  metricWeight: _parseDouble(json['metric_weight']),
  quantity: _parseDoubleNotNull(json['quantity']),
  reservedQuantity: json['reserved_quantity'] == null
      ? 0.0
      : _parseDoubleNotNull(json['reserved_quantity']),
  lowStockThreshold: _parseDouble(json['low_stock_threshold']),
  companyValues: json['company_values'] == null
      ? const []
      : _parseStringList(json['company_values']),
  lotNumber: json['lot_number'] as String?,
  heatNumber: json['heat_number'] as String?,
  rackShelf: json['rack_shelf'] as String?,
  optimumCapacity: _parseDouble(json['optimum_capacity']),
  qaStandard: json['qa_standard'] as String?,
);

Map<String, dynamic> _$ItemModelToJson(ItemModel instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'number': instance.number,
  'name_en': instance.nameEn,
  'name_he': instance.nameHe,
  'name_ar': instance.nameAr,
  'image_path': instance.imagePath,
  'system': instance.system?.toJson(),
  'location': instance.location?.toJson(),
  'color': instance.color?.toJson(),
  'group': instance.group?.toJson(),
  'height': instance.height,
  'metric_weight': instance.metricWeight,
  'quantity': instance.quantity,
  'reserved_quantity': instance.reservedQuantity,
  'low_stock_threshold': instance.lowStockThreshold,
  'company_values': instance.companyValues,
  'lot_number': instance.lotNumber,
  'heat_number': instance.heatNumber,
  'rack_shelf': instance.rackShelf,
  'optimum_capacity': instance.optimumCapacity,
  'qa_standard': instance.qaStandard,
};
