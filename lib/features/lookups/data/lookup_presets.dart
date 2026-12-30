import 'package:flutter/material.dart';
import 'models/lookup_item.dart';

class IsoUomPreset {
  final String value;
  final String label;

  const IsoUomPreset(this.value, this.label);
}

class RalColorPreset {
  final String name;
  final String hex;

  const RalColorPreset(this.name, this.hex);

  Color get color => parseHexColor(hex);
}

/// 7 ISO 80000 Unit of Measurement presets matching Web LookupsPage.tsx.
const List<IsoUomPreset> kIsoUomPresets = [
  IsoUomPreset('kg', 'Kilogram (kg)'),
  IsoUomPreset('meter', 'Linear Meter (m)'),
  IsoUomPreset('piece', 'Individual Piece'),
  IsoUomPreset('m²', 'Square Meter (m²)'),
  IsoUomPreset('metric ton', 'Metric Ton (1,000 kg)'),
  IsoUomPreset('coil', 'Continuous Slit Coil'),
  IsoUomPreset('bundle', 'Packaged Profile Lot'),
];

/// 9 RAL & Architectural Finish presets matching Web LookupsPage.tsx.
const List<RalColorPreset> kRalColorPresets = [
  RalColorPreset('RAL 9016 Traffic White', '#F8FAFC'),
  RalColorPreset('RAL 7016 Anthracite Grey', '#373E43'),
  RalColorPreset('RAL 9005 Jet Black', '#1A1A1A'),
  RalColorPreset('RAL 9006 White Aluminium', '#A5A8A6'),
  RalColorPreset('Silver Anodized 15µm', '#CBD5E1'),
  RalColorPreset('Bronze Anodized C33', '#78350F'),
  RalColorPreset('Champagne Anodized', '#D4AF37'),
  RalColorPreset('RAL 1013 Oyster White', '#E5E0D8'),
  RalColorPreset('Golden Oak Wood Effect', '#854D0E'),
];

Color parseHexColor(String hex) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final val = int.tryParse('FF$cleaned', radix: 16);
    if (val != null) return Color(val);
  } else if (cleaned.length == 8) {
    final val = int.tryParse(cleaned, radix: 16);
    if (val != null) return Color(val);
  }
  return const Color(0xFF94A3B8);
}

/// Port of web LookupsPage.tsx `deriveColorHex(name)` with deterministic HSL fallback.
Color deriveColorFromName(String name, {String? hexValue}) {
  if (hexValue != null && hexValue.trim().isNotEmpty) {
    return parseHexColor(hexValue);
  }

  final lower = name.toLowerCase();
  if (lower.contains('7016') || lower.contains('anthracite')) return const Color(0xFF373E43);
  if (lower.contains('9016') || lower.contains('traffic white')) return const Color(0xFFF8FAFC);
  if (lower.contains('9005') || lower.contains('black')) return const Color(0xFF1A1A1A);
  if (lower.contains('9006') || lower.contains('silver') || lower.contains('alumin')) {
    return const Color(0xFFA5A8A6);
  }
  if (lower.contains('bronze')) return const Color(0xFF78350F);
  if (lower.contains('champagne') || lower.contains('gold')) return const Color(0xFFD4AF37);
  if (lower.contains('1013') || lower.contains('oyster')) return const Color(0xFFE5E0D8);
  if (lower.contains('wood') || lower.contains('oak')) return const Color(0xFF854D0E);
  if (lower.contains('white')) return const Color(0xFFF1F5F9);
  if (lower.contains('grey') || lower.contains('gray')) return const Color(0xFF64748B);
  if (lower.contains('blue')) return const Color(0xFF2563EB);
  if (lower.contains('green')) return const Color(0xFF16A34A);
  if (lower.contains('red')) return const Color(0xFFDC2626);

  // Deterministic HSL hash fallback
  int hash = 0;
  for (final codeUnit in name.codeUnits) {
    hash = (hash * 31 + codeUnit) & 0x7fffffff;
  }
  final hue = (hash % 360).toDouble();
  return HSLColor.fromAHSL(1.0, hue, 0.42, 0.52).toColor();
}

String deriveDisplayCode(LookupTable table, String name, String id) {
  final ralMatch = RegExp(r'RAL\s*(\d{4})', caseSensitive: false).firstMatch(name);
  if (table == LookupTable.colors && ralMatch != null) {
    return 'RAL-${ralMatch.group(1)}';
  }
  final digits = RegExp(r'\d{3,4}').firstMatch(name);
  if (digits != null) {
    return '${table.codePrefix}-${digits.group(0)}';
  }
  final clean = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  final suffix = clean.length >= 3
      ? clean.substring(0, 3)
      : (id.length >= 4 ? id.substring(0, 4).toUpperCase() : '001');
  return '${table.codePrefix}-$suffix';
}
