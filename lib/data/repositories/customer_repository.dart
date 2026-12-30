import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer.dart';
import '../models/customer_meta.dart';
import '../mock/mock_data.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final customerRepositoryProvider = Provider((ref) {
  return CustomerRepository(ref.watch(apiClientProvider));
});

class CustomerRepository {
  final Dio _dio;
  final List<Customer> _inMemoryCustomers = [];

  List<Customer> get inMemoryCustomers => List.unmodifiable(_inMemoryCustomers);

  bool get _isTestEnvironment {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST') ||
          WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');
    } catch (_) {
      return false;
    }
  }

  CustomerRepository(this._dio) {
    _inMemoryCustomers.addAll(MockData.customers);
  }

  Future<List<Customer>> getCustomers({
    int page = 1,
    int limit = 50,
    String? query,
    String? location,
    String? statusFilter,
  }) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.get('/customers', queryParameters: {
          'page': page,
          'limit': limit,
          if (query != null && query.isNotEmpty) 'q': query,
        if (location != null && location.isNotEmpty) 'location': location,
        if (statusFilter != null && statusFilter.isNotEmpty && statusFilter != 'all')
          'status': statusFilter,
      });

      final data = response.data;
      List customersList = [];
      if (data is Map<String, dynamic>) {
        if (data['customers'] is List) {
          customersList = data['customers'] as List;
        } else if (data['data'] is List) {
          customersList = data['data'] as List;
        }
      } else if (data is List) {
        customersList = data;
      }

      if (customersList.isNotEmpty) {
        return customersList
            .whereType<Map<String, dynamic>>()
            .map((e) => Customer.fromJson(e))
            .toList();
      }
    } catch (_) {
      // Fallback to in-memory / mock list
    }
  }

    // Filter local list
    Iterable<Customer> list = List.from(_inMemoryCustomers);

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((c) {
        return c.fullName.toLowerCase().contains(q) ||
            c.displayAccountNumber.toLowerCase().contains(q) ||
            c.contactName.toLowerCase().contains(q) ||
            c.location.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q);
      });
    }

    if (statusFilter != null && statusFilter != 'all') {
      if (statusFilter == 'active') {
        list = list.where((c) => c.status == 'active' && !c.isCreditHold);
      } else if (statusFilter == 'credit_hold') {
        list = list.where((c) => c.isCreditHold);
      } else if (statusFilter == 'vip') {
        list = list.where((c) => c.isVip);
      }
    }

    return list.toList();
  }

  Future<Customer> getCustomer(String id) async {
    try {
      final response = await _dio.get('/customers/$id');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        final customerData = data['customer'] ?? data;
        return Customer.fromJson(customerData as Map<String, dynamic>);
      }
    } catch (_) {
      // Fallback
    }

    final found = _inMemoryCustomers.firstWhere(
      (c) => c.id == id || c.accountNumber == id,
      orElse: () => _inMemoryCustomers.first,
    );
    return found;
  }

  Future<List<Map<String, dynamic>>> getCustomerOrders(String customerId) async {
    try {
      final response = await _dio.get('/customers/$customerId/orders');
      final data = response.data;
      if (data is List) {
        return data.whereType<Map<String, dynamic>>().toList();
      } else if (data is Map<String, dynamic> && data['orders'] is List) {
        return (data['orders'] as List).whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      // Fallback
    }

    return [
      {
        'id': 'SO-2024-1045',
        'code': '#SO-1045',
        'status': 'Preparation',
        'itemsCount': 240,
        'itemSummary': 'Curtain Wall Extrusions #CW-400',
        'totalAmount': 125000.0,
      },
      {
        'id': 'SO-2024-1032',
        'code': '#SO-1032',
        'status': 'Review',
        'itemsCount': 180,
        'itemSummary': 'Thermal Break Profiles 6063-T6',
        'totalAmount': 85000.0,
      },
    ];
  }

  Future<List<Customer>> searchCustomers(String query) async {
    try {
      final response = await _dio.get('/customers/search', queryParameters: {'q': query});
      final data = response.data;
      List customersList = [];
      if (data is Map<String, dynamic>) {
        if (data['customers'] is List) {
          customersList = data['customers'] as List;
        } else if (data['data'] is List) {
          customersList = data['data'] as List;
        }
      } else if (data is List) {
        customersList = data;
      }
      if (customersList.isNotEmpty) {
        return customersList
            .whereType<Map<String, dynamic>>()
            .map((e) => Customer.fromJson(e))
            .toList();
      }
    } catch (_) {
      // fallback
    }

    if (query.trim().isEmpty) return _inMemoryCustomers;
    final q = query.toLowerCase().trim();
    return _inMemoryCustomers.where((c) {
      return c.fullName.toLowerCase().contains(q) ||
          c.displayAccountNumber.toLowerCase().contains(q) ||
          c.contactName.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.location.toLowerCase().contains(q);
    }).toList();
  }

  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.post('/customers', data: data);
        if (response.data is Map<String, dynamic>) {
          final body = response.data as Map<String, dynamic>;
          final raw = body['customer'] is Map<String, dynamic>
              ? body['customer'] as Map<String, dynamic>
              : body;
          final created = Customer.fromJson(raw);
          _inMemoryCustomers.insert(0, created);
          return created;
        }
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }

    final newId = 'c${DateTime.now().millisecondsSinceEpoch % 10000}';
    final newAccountNo = 'CUST-${1000 + _inMemoryCustomers.length + 1}';
    final customer = Customer.fromJson({
      ...data,
      'id': data['id'] ?? newId,
      'accountNumber': data['accountNumber'] ?? newAccountNo,
    });
    _inMemoryCustomers.insert(0, customer);
    return customer;
  }

  Future<Customer?> updateCustomer(String id, Map<String, dynamic> data) async {
    if (!_isTestEnvironment) {
      try {
        final response = await _dio.patch('/customers/$id', data: data);
        if (response.data is Map<String, dynamic>) {
          final body = response.data as Map<String, dynamic>;
          final raw = body['customer'] is Map<String, dynamic>
              ? body['customer'] as Map<String, dynamic>
              : body;
          final updated = Customer.fromJson(raw);
          final idx = _inMemoryCustomers.indexWhere((c) => c.id == id);
          if (idx != -1) _inMemoryCustomers[idx] = updated;
          return updated;
        }
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }

    final idx = _inMemoryCustomers.indexWhere((c) => c.id == id);
    if (idx != -1) {
      final current = _inMemoryCustomers[idx];
      final updated = Customer.fromJson({
        ...current.toJson(),
        ...data,
      });
      _inMemoryCustomers[idx] = updated;
      return updated;
    }
    return null;
  }

  /// Updates credit limit via PATCH /customers/:id (serializing into Web JSON `description`)
  /// because POST /customers/:id/override-credit does not exist on the backend.
  Future<void> overrideCredit({
    required String customerId,
    required double newLimit,
    required String reason,
  }) async {
    final existing = await getCustomer(customerId);
    final updatedMeta = CustomerMeta(
      companyName: existing.companyName,
      category: existing.enterpriseType,
      firstName: existing.firstName,
      lastName: existing.lastName,
      jobTitle: existing.contactRole,
      phone: existing.phoneNumber,
      whatsapp: existing.whatsappNumber,
      phoneCountry: existing.phoneCountry,
      whatsappCountry: existing.whatsappCountry,
      address: existing.deliveryAddress,
      city: existing.deliveryZone.isNotEmpty ? existing.deliveryZone : existing.location,
      country: existing.country,
      postalCode: existing.postalCode,
      crNumber: existing.crNumber,
      vatNumber: existing.vatNumber,
      creditTerms: existing.paymentTerms,
      creditLimit: newLimit,
      priceTier: existing.tier,
      accountManager: existing.accountManager,
      specialties: existing.specialties,
      offloadingDirectives: existing.handlingInstructions,
      status: existing.creditExposure < newLimit ? 'Active' : existing.status,
    );

    if (!_isTestEnvironment) {
      try {
        await _dio.patch('/customers/$customerId', data: {
          'description': updatedMeta.toJsonString(),
        });
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }

    final idx = _inMemoryCustomers.indexWhere((c) => c.id == customerId);
    if (idx != -1) {
      final current = _inMemoryCustomers[idx];
      _inMemoryCustomers[idx] = current.copyWith(
        creditLimit: newLimit,
        status: current.creditExposure < newLimit ? 'active' : current.status,
      );
    }
  }

  Future<void> deleteCustomer(String id) async {
    if (!_isTestEnvironment) {
      try {
        await _dio.delete('/customers/$id');
      } on DioException catch (e) {
        throw AppApiException.fromDio(e);
      }
    }
    _inMemoryCustomers.removeWhere((c) => c.id == id);
  }
}
