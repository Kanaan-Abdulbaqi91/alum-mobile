import 'package:albar_mobile/features/lookups/data/lookup_presets.dart';
import 'package:albar_mobile/features/lookups/data/models/lookup_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LookupTable metadata', () {
    test('companies maps to singularKey "company" (not "companie")', () {
      expect(LookupTable.companies.singularKey, 'company');
      expect(LookupTable.systems.singularKey, 'system');
      expect(LookupTable.locations.singularKey, 'location');
      expect(LookupTable.colors.singularKey, 'color');
      expect(LookupTable.groups.singularKey, 'group');
      expect(LookupTable.groups.hasUom, isTrue);
      expect(LookupTable.colors.isColor, isTrue);
    });
  });

  group('Lookup presets & color derivation', () {
    test('has 9 RAL presets and 7 ISO 80000 UoM presets', () {
      expect(kRalColorPresets.length, 9);
      expect(kIsoUomPresets.length, 7);
    });

    test('derives exact RAL hex colors and deterministic fallback', () {
      expect(deriveColorFromName('RAL 7016 Anthracite Grey'), const Color(0xFF373E43));
      expect(deriveColorFromName('RAL 9016 Traffic White'), const Color(0xFFF8FAFC));
      expect(deriveColorFromName('Custom Alloy Finish', hexValue: '#123456'), const Color(0xFF123456));
      expect(deriveDisplayCode(LookupTable.colors, 'RAL 9016 Traffic White', 'id-1'), 'RAL-9016');
      expect(deriveDisplayCode(LookupTable.systems, 'Klil 7000', 'id-2'), 'SYS-7000');
    });
  });
}
