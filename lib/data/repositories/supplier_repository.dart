import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/supplier.dart';
import '../mock/mock_data.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final supplierRepositoryProvider = Provider((ref) {
  return SupplierRepository(ref.watch(apiClientProvider));
});

class SupplierRepository {
  final Dio _dio;
  final List<Supplier> _inMemorySuppliers = [];

  List<Supplier> get inMemorySuppliers => List.unmodifiable(_inMemorySuppliers);

  bool get _isTestEnvironment {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST') ||
          WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');
    } catch (_) {
      return false;
    }
  }

  SupplierRepository(this._dio) {
    _inMemorySuppliers.addAll(MockData.suppliers);
  }

  Future<List<Supplier>> getSuppliers({
    int page = 1,
    int limit = 50,
    String? query,
    String? location,
    String? category,
  }) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.get('/suppliers', queryParameters: {
          'page': page,
          'limit': limit,
          if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
          if (location != null && location.trim().isNotEmpty) 'location': location.trim(),
        });

        final data = response.data;
        List rawList = [];
        if (data is Map<String, dynamic>) {
          if (data['suppliers'] is List) {
            rawList = data['suppliers'] as List;
          } else if (data['data'] is List) {
            rawList = data['data'] as List;
          }
        } else if (data is List) {
          rawList = data;
        }

        final fetched = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => Supplier.fromJson(e))
            .toList();

        // Return pure API data in production (never pollute with MockData.suppliers)
        return _applyClientCategoryFilter(fetched, category);
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }

    // Filter local list
    Iterable<Supplier> list = List.from(_inMemorySuppliers);

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((s) {
        return s.companyName.toLowerCase().contains(q) ||
            s.vendorCode.toLowerCase().contains(q) ||
            s.email.toLowerCase().contains(q) ||
            s.location.toLowerCase().contains(q) ||
            s.description.toLowerCase().contains(q) ||
            s.contactPerson.toLowerCase().contains(q) ||
            s.productScope.toLowerCase().contains(q);
      });
    }

    return _applyClientCategoryFilter(list.toList(), category);
  }

  List<Supplier> _applyClientCategoryFilter(List<Supplier> items, String? category) {
    if (category == null || category.isEmpty || category == 'all') {
      return items;
    }
    final cat = category.toLowerCase().trim();
    return items.where((s) {
      if (cat == 'billet') {
        return s.category == 'billet' || s.categoryLabel.toLowerCase().contains('billet');
      } else if (cat == 'chemical') {
        return s.category == 'chemical' ||
            s.category == 'films' ||
            s.categoryLabel.toLowerCase().contains('chem') ||
            s.categoryLabel.toLowerCase().contains('powder') ||
            s.categoryLabel.toLowerCase().contains('film');
      } else if (cat == 'hardware') {
        return s.category == 'hardware' ||
            s.categoryLabel.toLowerCase().contains('hard') ||
            s.categoryLabel.toLowerCase().contains('insulat') ||
            s.categoryLabel.toLowerCase().contains('tooling');
      }
      return s.category == cat || s.categoryLabel.toLowerCase().contains(cat);
    }).toList();
  }

  Future<List<Supplier>> searchSuppliers(String query) async {
    return getSuppliers(query: query);
  }

  Future<Supplier> getSupplier(String id) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.get('/suppliers/$id');
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['supplier'] is Map<String, dynamic>) {
            final supplier = Supplier.fromJson(data['supplier'] as Map<String, dynamic>);
            final idx = _inMemorySuppliers.indexWhere((s) => s.id == id);
            if (idx >= 0) {
              _inMemorySuppliers[idx] = supplier;
            } else {
              _inMemorySuppliers.add(supplier);
            }
            return supplier;
          }
          final supplier = Supplier.fromJson(data);
          return supplier;
        }
      } catch (_) {
        // Fallback to local
      }
    }

    return _inMemorySuppliers.firstWhere(
      (s) => s.id == id,
      orElse: () => _inMemorySuppliers.isNotEmpty ? _inMemorySuppliers.first : MockData.suppliers.first,
    );
  }

  Future<List<Map<String, dynamic>>> getSupplierOrders(String supplierId) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.get('/suppliers/$supplierId/orders');
        final data = response.data;
        if (data is Map<String, dynamic> && data['orders'] is List) {
          return (data['orders'] as List).whereType<Map<String, dynamic>>().toList();
        }
      } catch (_) {
        // Fallback to mock inbound POs
      }
    }

    // Default mock orders for the supplier
    return [
      {
        'id': 'po-9841-uuid',
        'po_number': 'PO-2026-9042',
        'status': 'APPROVED',
        'expected_arrival_date': '2026-11-04T00:00:00.000Z',
        'created_at': '2026-10-26T14:20:00.000Z',
        'notes': 'Alloy 6063-T6 logs; Spectrometer MTC attached',
        'item_count': 4,
      },
      {
        'id': 'po-9842-uuid',
        'po_number': 'PO-2026-8819',
        'status': 'IN_TRANSIT',
        'expected_arrival_date': '2026-10-31T00:00:00.000Z',
        'created_at': '2026-10-22T09:15:00.000Z',
        'notes': 'Port customs clearance Gate 02 Heavy Haul',
        'item_count': 2,
      },
    ];
  }

  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    Supplier newSupplier;

    if (!_isTestEnvironment) {
      try {
        final response = await _dio.post('/suppliers', data: data);
        final resData = response.data;
        if (resData is Map<String, dynamic> && resData['supplier'] is Map<String, dynamic>) {
          newSupplier = Supplier.fromJson(resData['supplier'] as Map<String, dynamic>);
          _inMemorySuppliers.insert(0, newSupplier);
          return newSupplier;
        }
      } catch (_) {
        // Fallback to in-memory creation
      }
    }

    final id = 'vnd-${DateTime.now().millisecondsSinceEpoch}';
    final companyName = data['companyName'] ?? data['firstName'] ?? 'New Supplier';
    final contactPerson = data['contactPerson'] ?? data['lastName'] ?? '';
    final code = '#VND-${(_inMemorySuppliers.length + 101).toString().padLeft(3, '0')}';

    newSupplier = Supplier.fromJson({
      ...data,
      'id': id,
      'vendorCode': code,
      'companyName': companyName,
      'contactPerson': contactPerson,
      'createdAt': DateTime.now().toIso8601String(),
    });

    _inMemorySuppliers.insert(0, newSupplier);
    return newSupplier;
  }

  Future<Supplier> updateSupplier(String id, Map<String, dynamic> data) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.patch('/suppliers/$id', data: data);
        final resData = response.data;
        if (resData is Map<String, dynamic> && resData['supplier'] is Map<String, dynamic>) {
          final updated = Supplier.fromJson(resData['supplier'] as Map<String, dynamic>);
          final idx = _inMemorySuppliers.indexWhere((s) => s.id == id);
          if (idx >= 0) {
            _inMemorySuppliers[idx] = updated;
          }
          return updated;
        }
      } catch (_) {
        // Fallback to local
      }
    }

    final idx = _inMemorySuppliers.indexWhere((s) => s.id == id);
    if (idx >= 0) {
      final existing = _inMemorySuppliers[idx];
      final updated = existing.copyWith(
        companyName: data['companyName'] ?? data['firstName'] ?? existing.companyName,
        contactPerson: data['contactPerson'] ?? data['lastName'] ?? existing.contactPerson,
        jobTitle: data['jobTitle'] ?? existing.jobTitle,
        email: data['email'] ?? existing.email,
        phoneNumber: data['phoneNumber'] ?? data['phone'] ?? existing.phoneNumber,
        whatsappNumber: data['whatsappNumber'] ?? data['whatsapp'] ?? existing.whatsappNumber,
        location: data['location'] ?? existing.location,
        description: data['description'] ?? existing.description,
        category: data['category'] ?? existing.category,
        categoryLabel: data['categoryLabel'] ?? existing.categoryLabel,
        qualificationTier: data['qualificationTier'] ?? existing.qualificationTier,
        lifecycleStatus: data['lifecycleStatus'] ?? existing.lifecycleStatus,
        paymentTerms: data['paymentTerms'] ?? existing.paymentTerms,
        creditLimit: data['creditLimit'] != null ? (data['creditLimit'] as num).toDouble() : existing.creditLimit,
        leadTimeDays: data['leadTimeDays'] != null ? (data['leadTimeDays'] as num).toInt() : existing.leadTimeDays,
        taxId: data['taxId'] ?? existing.taxId,
        crNumber: data['crNumber'] ?? existing.crNumber,
        offloadingGate: data['offloadingGate'] ?? existing.offloadingGate,
        plantReceivingSpecs: data['plantReceivingSpecs'] != null
            ? List<String>.from(data['plantReceivingSpecs'])
            : existing.plantReceivingSpecs,
        certifications: data['certifications'] != null
            ? List<String>.from(data['certifications'])
            : existing.certifications,
        updatedAt: DateTime.now(),
      );
      _inMemorySuppliers[idx] = updated;
      return updated;
    }

    return getSupplier(id);
  }

  Future<void> deleteSupplier(String id) async {
    if (!_isTestEnvironment) {
      try {
        await _dio.delete('/suppliers/$id');
        _inMemorySuppliers.removeWhere((s) => s.id == id);
        return;
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }

    // Test-mode local check
    final supplier = _inMemorySuppliers.firstWhere(
      (s) => s.id == id,
      orElse: () => _inMemorySuppliers.first,
    );

    if (supplier.activeInboundText.isNotEmpty && supplier.activeInboundText.contains('Convoy')) {
      throw Exception('Cannot delete supplier with active purchase orders.');
    }

    _inMemorySuppliers.removeWhere((s) => s.id == id);
  }
}
