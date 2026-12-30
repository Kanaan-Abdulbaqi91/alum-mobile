import 'package:flutter/material.dart';

/// All 5 tenant-scoped master data lookup tables backed by `/api/lookups/:table`.
enum LookupTable {
  systems,
  locations,
  colors,
  groups,
  companies;

  String get apiSegment => name;

  String get singularKey {
    switch (this) {
      case LookupTable.systems:
        return 'system';
      case LookupTable.locations:
        return 'location';
      case LookupTable.colors:
        return 'color';
      case LookupTable.groups:
        return 'group';
      case LookupTable.companies:
        return 'company';
    }
  }

  String get permissionPrefix => name;

  String get codePrefix {
    switch (this) {
      case LookupTable.systems:
        return 'SYS';
      case LookupTable.locations:
        return 'LOC';
      case LookupTable.colors:
        return 'RAL';
      case LookupTable.groups:
        return 'GRP';
      case LookupTable.companies:
        return 'CMP';
    }
  }

  bool get hasUom => this == LookupTable.groups;
  bool get isColor => this == LookupTable.colors;

  String get title {
    switch (this) {
      case LookupTable.systems:
        return 'Systems';
      case LookupTable.locations:
        return 'Locations';
      case LookupTable.colors:
        return 'Colors';
      case LookupTable.groups:
        return 'Groups';
      case LookupTable.companies:
        return 'Companies';
    }
  }

  String get singularTitle {
    switch (this) {
      case LookupTable.systems:
        return 'System';
      case LookupTable.locations:
        return 'Location';
      case LookupTable.colors:
        return 'Color';
      case LookupTable.groups:
        return 'Group';
      case LookupTable.companies:
        return 'Company';
    }
  }

  String get subtitle {
    switch (this) {
      case LookupTable.systems:
        return 'Profiles & Series';
      case LookupTable.locations:
        return 'Warehouse Bays & Zones';
      case LookupTable.colors:
        return 'RAL & Anodized Finishes';
      case LookupTable.groups:
        return 'Categories & ISO UoM';
      case LookupTable.companies:
        return 'Manufacturer Catalogs';
    }
  }

  IconData get icon {
    switch (this) {
      case LookupTable.systems:
        return Icons.schema_outlined;
      case LookupTable.locations:
        return Icons.warehouse_outlined;
      case LookupTable.colors:
        return Icons.palette_outlined;
      case LookupTable.groups:
        return Icons.category_outlined;
      case LookupTable.companies:
        return Icons.corporate_fare_outlined;
    }
  }

  static LookupTable fromPath(String raw) {
    final normalized = raw.trim().toLowerCase();
    return LookupTable.values.firstWhere(
      (t) => t.name == normalized,
      orElse: () => LookupTable.systems,
    );
  }
}

class LookupItem {
  final String id;
  final String name;
  final String? unitOfMeasurement;
  final String? colorCode;
  final String? hexValue;
  final String? colorType;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const LookupItem({
    required this.id,
    required this.name,
    this.unitOfMeasurement,
    this.colorCode,
    this.hexValue,
    this.colorType,
    this.createdAt,
    this.updatedAt,
  });

  factory LookupItem.fromJson(Map<String, dynamic> json) {
    return LookupItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      unitOfMeasurement:
          (json['unit_of_measurement'] ?? json['unitOfMeasurement'])?.toString(),
      colorCode: (json['color_code'] ?? json['colorCode'])?.toString(),
      hexValue: (json['hex_value'] ?? json['hexValue'])?.toString(),
      colorType: (json['color_type'] ?? json['colorType'])?.toString(),
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    return DateTime.tryParse(raw.toString());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (unitOfMeasurement != null) 'unitOfMeasurement': unitOfMeasurement,
        if (colorCode != null) 'colorCode': colorCode,
        if (hexValue != null) 'hexValue': hexValue,
        if (colorType != null) 'colorType': colorType,
      };
}
