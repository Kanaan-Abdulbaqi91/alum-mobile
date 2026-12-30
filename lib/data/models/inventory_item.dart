import 'package:json_annotation/json_annotation.dart';

part 'inventory_item.g.dart';

@JsonSerializable(createFactory: false)
class InventoryItem {
  final String id;
  @JsonKey(defaultValue: '')
  final String code;
  @JsonKey(defaultValue: '')
  final String number;
  @JsonKey(defaultValue: '')
  final String nameEn;
  @JsonKey(defaultValue: '')
  final String nameAr;
  @JsonKey(defaultValue: '')
  final String nameHe;
  @JsonKey(defaultValue: '')
  final String system;
  @JsonKey(defaultValue: '')
  final String location;
  @JsonKey(defaultValue: '')
  final String color;
  @JsonKey(defaultValue: '')
  final String group;
  @JsonKey(defaultValue: 0)
  final double height;
  @JsonKey(defaultValue: 0)
  final double quantity; // e.g., kg, pcs, meters
  @JsonKey(defaultValue: 0)
  final double reservedQuantity;
  @JsonKey(defaultValue: 0)
  final double lowStockThreshold;
  final String? imagePath;

  const InventoryItem({
    required this.id,
    this.code = '',
    this.number = '',
    this.nameEn = '',
    this.nameAr = '',
    this.nameHe = '',
    this.system = '',
    this.location = '',
    this.color = '',
    this.group = '',
    this.height = 0,
    this.quantity = 0,
    this.reservedQuantity = 0,
    this.lowStockThreshold = 0,
    this.imagePath,
  });

  static String _parseLookup(dynamic val, [dynamic fallback]) {
    if (val is String && val.trim().isNotEmpty) return val.trim();
    if (fallback is String && fallback.trim().isNotEmpty) return fallback.trim();
    if (val is Map && val.containsKey('name')) {
      return val['name']?.toString().trim() ?? '';
    }
    if (fallback is Map && fallback.containsKey('name')) {
      return fallback['name']?.toString().trim() ?? '';
    }
    return '';
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id']?.toString() ?? '',
      code: (json['code'] ?? json['sku'] ?? json['item_code'] ?? '')?.toString().trim() ?? '',
      number: (json['number'] ?? json['item_number'] ?? '')?.toString().trim() ?? '',
      nameEn: (json['nameEn'] ?? json['name_en'] ?? json['name'] ?? '')?.toString().trim() ?? '',
      nameAr: (json['nameAr'] ?? json['name_ar'] ?? '')?.toString().trim() ?? '',
      nameHe: (json['nameHe'] ?? json['name_he'] ?? '')?.toString().trim() ?? '',
      system: _parseLookup(json['system'], json['system_name'] ?? json['systemName']),
      location: _parseLookup(json['location'], json['location_name'] ?? json['locationName']),
      color: _parseLookup(json['color'], json['color_name'] ?? json['colorName']),
      group: _parseLookup(json['group'], json['group_name'] ?? json['groupName']),
      height: _parseDouble(json['height']),
      quantity: _parseDouble(json['quantity'] ?? json['qty']),
      reservedQuantity: _parseDouble(json['reservedQuantity'] ?? json['reserved_quantity']),
      lowStockThreshold: _parseDouble(json['lowStockThreshold'] ?? json['low_stock_threshold']),
      imagePath: (json['imagePath'] ?? json['image_path'])?.toString().trim(),
    );
  }

  Map<String, dynamic> toJson() => _$InventoryItemToJson(this);

  bool get isLowStock => quantity <= lowStockThreshold;

  double get availableQty => quantity - reservedQuantity;
}
