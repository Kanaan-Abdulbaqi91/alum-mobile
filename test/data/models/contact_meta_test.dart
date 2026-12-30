import 'dart:convert';
import 'package:albar_mobile/data/models/customer.dart';
import 'package:albar_mobile/data/models/customer_meta.dart';
import 'package:albar_mobile/data/models/supplier_meta.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomerMeta Web JSON & legacy pipe compatibility', () {
    test('parses canonical Web JSON and hydrates Customer', () {
      final webJson = jsonEncode({
        'companyName': 'Acme Facades LLC',
        'firstName': 'Ahmad',
        'lastName': 'Al-Ghamdi',
        'phone': '+966 50 123 4567',
        'crNumber': 'CR-1010-982341',
        'vatNumber': '300123456700003',
        'creditLimit': 150000,
        'creditTerms': 'Net 30',
        'priceTier': 'VIP',
        'specialties': ['Thermal Break', 'Curtain Wall'],
        'status': 'Active',
      });

      final customer = Customer.fromJson({
        'id': 'cust-1',
        'firstName': 'Acme Facades LLC',
        'lastName': 'Ahmad Al-Ghamdi',
        'email': 'ahmad@acme.com',
        'location': 'Riyadh',
        'description': webJson,
      });

      expect(customer.companyName, 'Acme Facades LLC');
      expect(customer.crNumber, 'CR-1010-982341');
      expect(customer.vatNumber, '300123456700003');
      expect(customer.creditLimit, 150000.0);
      expect(customer.specialties, ['Thermal Break', 'Curtain Wall']);
      expect(customer.tier, 'VIP');
    });

    test('parses legacy mobile pipe-delimited string cleanly', () {
      final meta = CustomerMeta.parse(
        'Gulf Metals | CR: CR-991 | VAT: 300999 | Phone: +966 55 111 2222 | Terms: Net 45 | Credit: 200000 SAR | Specs: Louvers, Doors',
      );
      expect(meta.companyName, 'Gulf Metals');
      expect(meta.crNumber, 'CR-991');
      expect(meta.vatNumber, '300999');
      expect(meta.creditLimit, 200000.0);
      expect(meta.specialties, ['Louvers', 'Doors']);
    });
  });

  group('SupplierMeta Web JSON & status normalization', () {
    test('normalizes Web status variants and offloading keys', () {
      expect(SupplierMeta.normalizeStatus('Under Review'), 'On Hold');
      expect(SupplierMeta.normalizeStatus('Suspended'), 'Inactive');
      expect(SupplierMeta.normalizeStatus('Active'), 'Active');

      final specs = SupplierMeta.normalizeOffloadingSpecs([
        'Forklift Side-Load',
        'Tarped Trucks Only',
        '6.5m Overhead Crane Clearance',
      ]);
      expect(specs, ['sideForklift', 'tarpedFlatbed', 'overheadCrane']);
    });

    test('parses legacy mobile semicolon string', () {
      final meta = SupplierMeta.parse('Tier-1; Billet Foundry; Gate 02');
      expect(meta.tier, 'Tier-1');
      expect(meta.category, 'Billet Foundry');
      expect(meta.notes, 'Gate 02');
    });
  });
}
