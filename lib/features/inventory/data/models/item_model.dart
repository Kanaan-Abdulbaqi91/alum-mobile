import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:json_annotation/json_annotation.dart';
import 'lookup_models.dart';

part 'item_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ItemModel {
  final String id;
  final String? code;
  final String? number;
  
  @JsonKey(name: 'name_en')
  final String? nameEn;
  
  @JsonKey(name: 'name_he')
  final String? nameHe;
  
  @JsonKey(name: 'name_ar')
  final String? nameAr;
  
  @JsonKey(name: 'image_path')
  final String? imagePath;
  
  @JsonKey(fromJson: _parseSystem)
  final SystemModel? system;
  @JsonKey(fromJson: _parseLocation)
  final LocationModel? location;
  @JsonKey(fromJson: _parseColor)
  final ColorModel? color;
  @JsonKey(fromJson: _parseGroup)
  final GroupModel? group;
  
  @JsonKey(fromJson: _parseDouble)
  final double? height;
  
  @JsonKey(name: 'metric_weight', fromJson: _parseDouble)
  final double? metricWeight;
  
  @JsonKey(fromJson: _parseDoubleNotNull)
  final double quantity;
  
  @JsonKey(name: 'reserved_quantity', fromJson: _parseDoubleNotNull)
  final double reservedQuantity;
  
  @JsonKey(name: 'low_stock_threshold', fromJson: _parseDouble)
  final double? lowStockThreshold;

  @JsonKey(name: 'company_values', fromJson: _parseStringList)
  final List<String> companyValues;

  @JsonKey(name: 'lot_number')
  final String? lotNumber;

  @JsonKey(name: 'heat_number')
  final String? heatNumber;

  @JsonKey(name: 'rack_shelf')
  final String? rackShelf;

  @JsonKey(name: 'optimum_capacity', fromJson: _parseDouble)
  final double? optimumCapacity;

  @JsonKey(name: 'qa_standard')
  final String? qaStandard;

  ItemModel({
    required this.id,
    this.code,
    this.number,
    this.nameEn,
    this.nameHe,
    this.nameAr,
    this.imagePath,
    this.system,
    this.location,
    this.color,
    this.group,
    this.height,
    this.metricWeight,
    required this.quantity,
    this.reservedQuantity = 0.0,
    this.lowStockThreshold,
    this.companyValues = const [],
    this.lotNumber,
    this.heatNumber,
    this.rackShelf,
    this.optimumCapacity,
    this.qaStandard,
  });

  // Integer compatibility getter for legacy code
  int get quantityInt => quantity.round();

  // Stock status checks
  bool get isLowStock => lowStockThreshold != null && quantity <= lowStockThreshold!;
  bool get isModerateStock =>
      lowStockThreshold != null && !isLowStock && quantity <= (lowStockThreshold! * 1.5);

  // Effective Company Code (Klil-first precedence)
  String get effectiveCode {
    if (companyValues.isNotEmpty) {
      final klilMatch = companyValues.firstWhere(
        (v) => v.toUpperCase().contains('KLIL'),
        orElse: () => '',
      );
      if (klilMatch.isNotEmpty) return klilMatch;
    }
    if (code != null && code!.trim().isNotEmpty) return code!.trim();
    if (number != null && number!.trim().isNotEmpty) return number!.trim();
    if (lotNumber != null && lotNumber!.trim().isNotEmpty) return 'LOT #$lotNumber';
    return id.length > 8 ? id.substring(0, 8).toUpperCase() : id;
  }

  // Barcode / Lot string with HT details
  String get lotDetailsDisplay {
    final buffer = StringBuffer();
    if (lotNumber != null && lotNumber!.isNotEmpty) {
      buffer.write('LOT #$lotNumber');
    } else if (number != null && number!.isNotEmpty) {
      buffer.write('CODE #$number');
    } else if (code != null && code!.isNotEmpty) {
      buffer.write(code);
    }
    if (heatNumber != null && heatNumber!.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.write(' · ');
      buffer.write('HT #$heatNumber');
    } else if (qaStandard != null && qaStandard!.isNotEmpty) {
      if (buffer.isNotEmpty) buffer.write(' · ');
      buffer.write(qaStandard);
    }
    return buffer.isEmpty ? effectiveCode : buffer.toString();
  }

  // Display Name based on active locale
  String getDisplayName(Locale locale) {
    if (locale.languageCode == 'ar') {
      if (nameAr != null && nameAr!.trim().isNotEmpty) return nameAr!.trim();
      if (nameEn != null && nameEn!.trim().isNotEmpty) return nameEn!.trim();
      return effectiveCode;
    } else if (locale.languageCode == 'he') {
      if (nameHe != null && nameHe!.trim().isNotEmpty) return nameHe!.trim();
      if (nameEn != null && nameEn!.trim().isNotEmpty) return nameEn!.trim();
      return effectiveCode;
    } else {
      if (nameEn != null && nameEn!.trim().isNotEmpty) return nameEn!.trim();
      if (nameAr != null && nameAr!.trim().isNotEmpty) return nameAr!.trim();
      if (nameHe != null && nameHe!.trim().isNotEmpty) return nameHe!.trim();
      return effectiveCode;
    }
  }

  // Secondary subtitle name in muted/italic styling
  String? getSecondaryName(Locale locale) {
    if (locale.languageCode == 'ar') {
      return (nameEn != null && nameEn!.trim().isNotEmpty) ? nameEn!.trim() : null;
    } else if (locale.languageCode == 'he') {
      return (nameEn != null && nameEn!.trim().isNotEmpty) ? nameEn!.trim() : null;
    } else {
      if (nameAr != null && nameAr!.trim().isNotEmpty) return nameAr!.trim();
      if (nameHe != null && nameHe!.trim().isNotEmpty) return nameHe!.trim();
      return null;
    }
  }

  // Unit of measure
  String get unitOfMeasure {
    if (group?.unitOfMeasurement != null && group!.unitOfMeasurement!.isNotEmpty) {
      return group!.unitOfMeasurement!.toUpperCase();
    }
    return 'PCS';
  }

  // Formatted quantity with unit
  String get formattedQuantity {
    if (quantity % 1 == 0) {
      if (unitOfMeasure == 'MT') {
        return NumberFormat('#,##0.0').format(quantity);
      }
      return NumberFormat('#,##0').format(quantity);
    }
    return NumberFormat('#,##0.0').format(quantity);
  }

  // Capacity Percentage (0.0 to 1.0)
  double get capacityPercentage {
    if (optimumCapacity != null && optimumCapacity! > 0) {
      return (quantity / optimumCapacity!).clamp(0.0, 1.0);
    }
    if (lowStockThreshold != null && lowStockThreshold! > 0) {
      return (quantity / (lowStockThreshold! * 2.5)).clamp(0.0, 1.0);
    }
    return 0.75;
  }

  int get capacityPercentageInt => (capacityPercentage * 100).round();

  factory ItemModel.fromJson(Map<String, dynamic> json) => _$ItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$ItemModelToJson(this);

  ItemModel copyWith({
    String? id,
    String? code,
    String? number,
    String? nameEn,
    String? nameHe,
    String? nameAr,
    String? imagePath,
    SystemModel? system,
    LocationModel? location,
    ColorModel? color,
    GroupModel? group,
    double? height,
    double? metricWeight,
    double? quantity,
    double? reservedQuantity,
    double? lowStockThreshold,
    List<String>? companyValues,
    String? lotNumber,
    String? heatNumber,
    String? rackShelf,
    double? optimumCapacity,
    String? qaStandard,
  }) {
    return ItemModel(
      id: id ?? this.id,
      code: code ?? this.code,
      number: number ?? this.number,
      nameEn: nameEn ?? this.nameEn,
      nameHe: nameHe ?? this.nameHe,
      nameAr: nameAr ?? this.nameAr,
      imagePath: imagePath ?? this.imagePath,
      system: system ?? this.system,
      location: location ?? this.location,
      color: color ?? this.color,
      group: group ?? this.group,
      height: height ?? this.height,
      metricWeight: metricWeight ?? this.metricWeight,
      quantity: quantity ?? this.quantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      companyValues: companyValues ?? this.companyValues,
      lotNumber: lotNumber ?? this.lotNumber,
      heatNumber: heatNumber ?? this.heatNumber,
      rackShelf: rackShelf ?? this.rackShelf,
      optimumCapacity: optimumCapacity ?? this.optimumCapacity,
      qaStandard: qaStandard ?? this.qaStandard,
    );
  }

  static SystemModel? _parseSystem(dynamic val) {
    if (val == null) return null;
    if (val is SystemModel) return val;
    if (val is Map<String, dynamic>) {
      return SystemModel(id: val['id']?.toString() ?? '', name: val['name']?.toString() ?? '');
    }
    if (val is String) return SystemModel(id: val, name: val);
    return null;
  }

  static LocationModel? _parseLocation(dynamic val) {
    if (val == null) return null;
    if (val is LocationModel) return val;
    if (val is Map<String, dynamic>) {
      return LocationModel(id: val['id']?.toString() ?? '', name: val['name']?.toString() ?? '');
    }
    if (val is String) return LocationModel(id: val, name: val);
    return null;
  }

  static ColorModel? _parseColor(dynamic val) {
    if (val == null) return null;
    if (val is ColorModel) return val;
    if (val is Map<String, dynamic>) {
      return ColorModel(id: val['id']?.toString() ?? '', name: val['name']?.toString() ?? '');
    }
    if (val is String) return ColorModel(id: val, name: val);
    return null;
  }

  static GroupModel? _parseGroup(dynamic val) {
    if (val == null) return null;
    if (val is GroupModel) return val;
    if (val is Map<String, dynamic>) {
      return GroupModel.fromJson(val);
    }
    if (val is String) return GroupModel(id: val, name: val);
    return null;
  }
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

double _parseDoubleNotNull(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

List<String> _parseStringList(dynamic value) {
  if (value == null) return const [];
  if (value is List) return value.map((e) => e.toString()).toList();
  return const [];
}
