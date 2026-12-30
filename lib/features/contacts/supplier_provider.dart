import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/country_code_picker.dart';
import '../../data/models/supplier.dart';
import '../../data/models/supplier_meta.dart';
import '../../data/repositories/supplier_repository.dart';

class SupplierState {
  final List<Supplier> suppliers;
  final List<Supplier> filteredSuppliers;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final String activeFilter; // 'all', 'billet', 'chemical', 'hardware'
  final String searchQuery;
  final int activeVendorsCount;
  final int openPOsCount;
  final int billetInflowMT;
  final double onTimeRate;
  final Map<String, int> counts;

  const SupplierState({
    this.suppliers = const [],
    this.filteredSuppliers = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.activeFilter = 'all',
    this.searchQuery = '',
    this.activeVendorsCount = 16,
    this.openPOsCount = 9,
    this.billetInflowMT = 850,
    this.onTimeRate = 98.4,
    this.counts = const {
      'all': 16,
      'billet': 4,
      'chemical': 5,
      'hardware': 7,
    },
  });

  SupplierState copyWith({
    List<Supplier>? suppliers,
    List<Supplier>? filteredSuppliers,
    bool? isLoading,
    bool? isRefreshing,
    String? error,
    String? activeFilter,
    String? searchQuery,
    int? activeVendorsCount,
    int? openPOsCount,
    int? billetInflowMT,
    double? onTimeRate,
    Map<String, int>? counts,
  }) {
    return SupplierState(
      suppliers: suppliers ?? this.suppliers,
      filteredSuppliers: filteredSuppliers ?? this.filteredSuppliers,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      error: error,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      activeVendorsCount: activeVendorsCount ?? this.activeVendorsCount,
      openPOsCount: openPOsCount ?? this.openPOsCount,
      billetInflowMT: billetInflowMT ?? this.billetInflowMT,
      onTimeRate: onTimeRate ?? this.onTimeRate,
      counts: counts ?? this.counts,
    );
  }
}

class SupplierNotifier extends Notifier<SupplierState> {
  SupplierRepository get _repo => ref.read(supplierRepositoryProvider);
  Timer? _debounceTimer;

  @override
  SupplierState build() {
    final list = _repo.inMemorySuppliers;
    final counts = _calculateCounts(list);

    return SupplierState(
      suppliers: list,
      filteredSuppliers: list,
      activeVendorsCount: counts['all'] ?? 16,
      openPOsCount: 9,
      billetInflowMT: 850,
      onTimeRate: 98.4,
      counts: counts,
    );
  }

  Map<String, int> _calculateCounts(List<Supplier> list) {
    int billetCount = 0;
    int chemicalCount = 0;
    int hardwareCount = 0;

    for (final s in list) {
      final cat = s.category.toLowerCase();
      final label = s.categoryLabel.toLowerCase();
      if (cat == 'billet' || label.contains('billet')) {
        billetCount++;
      } else if (cat == 'chemical' || cat == 'films' || label.contains('chem') || label.contains('powder') || label.contains('film')) {
        chemicalCount++;
      } else if (cat == 'hardware' || label.contains('hard') || label.contains('insulat') || label.contains('tooling')) {
        hardwareCount++;
      } else {
        hardwareCount++;
      }
    }

    return {
      'all': list.length,
      'billet': billetCount,
      'chemical': chemicalCount,
      'hardware': hardwareCount,
    };
  }

  Future<void> loadSuppliers({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(isRefreshing: true, error: null);
    } else {
      state = state.copyWith(isLoading: true, error: null);
    }

    try {
      final list = await _repo.getSuppliers(
        query: state.searchQuery,
        category: state.activeFilter,
      );
      final allList = _repo.inMemorySuppliers;
      final counts = _calculateCounts(allList);

      state = state.copyWith(
        suppliers: allList,
        filteredSuppliers: list,
        isLoading: false,
        isRefreshing: false,
        counts: counts,
        activeVendorsCount: counts['all'] ?? 16,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        error: e.toString(),
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applyFilters();
    });
  }

  void setCategoryFilter(String category) {
    state = state.copyWith(activeFilter: category);
    _applyFilters();
  }

  void resetFilters() {
    state = state.copyWith(
      activeFilter: 'all',
      searchQuery: '',
    );
    _applyFilters();
  }

  void _applyFilters() {
    Iterable<Supplier> result = List.from(state.suppliers);

    if (state.searchQuery.trim().isNotEmpty) {
      final q = state.searchQuery.toLowerCase().trim();
      result = result.where((s) {
        return s.companyName.toLowerCase().contains(q) ||
            s.vendorCode.toLowerCase().contains(q) ||
            s.email.toLowerCase().contains(q) ||
            s.location.toLowerCase().contains(q) ||
            s.description.toLowerCase().contains(q) ||
            s.contactPerson.toLowerCase().contains(q) ||
            s.productScope.toLowerCase().contains(q);
      });
    }

    if (state.activeFilter != 'all') {
      final cat = state.activeFilter.toLowerCase();
      result = result.where((s) {
        final sCat = s.category.toLowerCase();
        final sLabel = s.categoryLabel.toLowerCase();
        if (cat == 'billet') {
          return sCat == 'billet' || sLabel.contains('billet');
        } else if (cat == 'chemical') {
          return sCat == 'chemical' ||
              sCat == 'films' ||
              sLabel.contains('chem') ||
              sLabel.contains('powder') ||
              sLabel.contains('film');
        } else if (cat == 'hardware') {
          return sCat == 'hardware' ||
              sLabel.contains('hard') ||
              sLabel.contains('insulat') ||
              sLabel.contains('tooling');
        }
        return sCat == cat;
      });
    }

    state = state.copyWith(filteredSuppliers: result.toList());
  }

  Future<void> deleteSupplier(String id) async {
    try {
      await _repo.deleteSupplier(id);
      final updatedList = state.suppliers.where((s) => s.id != id).toList();
      final counts = _calculateCounts(updatedList);
      state = state.copyWith(
        suppliers: updatedList,
        counts: counts,
        activeVendorsCount: counts['all'] ?? 16,
      );
      _applyFilters();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }
}

final supplierProvider = NotifierProvider<SupplierNotifier, SupplierState>(SupplierNotifier.new);

// Inbound orders future provider
final supplierOrdersProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, supplierId) async {
  final repo = ref.watch(supplierRepositoryProvider);
  return repo.getSupplierOrders(supplierId);
});

// Form state & provider
class SupplierFormState {
  final bool isLoading;
  final bool isSaving;
  final bool isDraftSaved;
  final String? error;
  final String vendorCode;
  final String lifecycleStatus;
  final String companyName;
  final String category;
  final String qualificationTier;
  final String contactPerson;
  final String jobTitle;
  final String email;
  final String phoneCountry;
  final String phoneNumber;
  final String whatsappCountry;
  final String whatsappNumber;
  final String paymentTerms;
  final double creditLimit;
  final int leadTimeDays;
  final String taxId;
  final String crNumber;
  final String location;
  final String address;
  final String city;
  final String country;
  final String currency;
  final String notes;
  final String offloadingGate;
  final List<String> plantReceivingSpecs;
  final List<String> certifications;
  final Map<String, String> validationErrors;
  final bool isDirty;
  final bool isEdit;
  final String? editingSupplierId;

  const SupplierFormState({
    this.isLoading = false,
    this.isSaving = false,
    this.isDraftSaved = false,
    this.error,
    this.vendorCode = '',
    this.lifecycleStatus = 'Active (Approved)',
    this.companyName = '',
    this.category = 'Raw Materials (Billets/Ingots 6063)',
    this.qualificationTier = 'Tier-1 Direct Smelter Supplier (High Cap)',
    this.contactPerson = '',
    this.jobTitle = '',
    this.email = '',
    this.phoneCountry = '+966',
    this.phoneNumber = '',
    this.whatsappCountry = '+966',
    this.whatsappNumber = '',
    this.paymentTerms = 'Net 30 Days',
    this.creditLimit = 0.0,
    this.leadTimeDays = 14,
    this.taxId = '',
    this.crNumber = '',
    this.location = '',
    this.address = '',
    this.city = '',
    this.country = '',
    this.currency = '',
    this.notes = '',
    this.offloadingGate = 'Primary Offloading Gate 02 (Heavy Haul)',
    this.plantReceivingSpecs = const [],
    this.certifications = const [],
    this.validationErrors = const {},
    this.isDirty = false,
    this.isEdit = false,
    this.editingSupplierId,
  });

  bool get isEmailDomainVerified {
    if (email.isEmpty) return false;
    final parts = email.split('@');
    return parts.length == 2 && parts[1].contains('.') && parts[1].length > 3;
  }

  String get emailDomain {
    if (!isEmailDomainVerified) return '';
    return email.split('@')[1];
  }

  SupplierFormState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isDraftSaved,
    String? error,
    String? vendorCode,
    String? lifecycleStatus,
    String? companyName,
    String? category,
    String? qualificationTier,
    String? contactPerson,
    String? jobTitle,
    String? email,
    String? phoneCountry,
    String? phoneNumber,
    String? whatsappCountry,
    String? whatsappNumber,
    String? paymentTerms,
    double? creditLimit,
    int? leadTimeDays,
    String? taxId,
    String? crNumber,
    String? location,
    String? address,
    String? city,
    String? country,
    String? currency,
    String? notes,
    String? offloadingGate,
    List<String>? plantReceivingSpecs,
    List<String>? certifications,
    Map<String, String>? validationErrors,
    bool? isDirty,
    bool? isEdit,
    String? editingSupplierId,
  }) {
    return SupplierFormState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isDraftSaved: isDraftSaved ?? this.isDraftSaved,
      error: error,
      vendorCode: vendorCode ?? this.vendorCode,
      lifecycleStatus: lifecycleStatus ?? this.lifecycleStatus,
      companyName: companyName ?? this.companyName,
      category: category ?? this.category,
      qualificationTier: qualificationTier ?? this.qualificationTier,
      contactPerson: contactPerson ?? this.contactPerson,
      jobTitle: jobTitle ?? this.jobTitle,
      email: email ?? this.email,
      phoneCountry: phoneCountry ?? this.phoneCountry,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappCountry: whatsappCountry ?? this.whatsappCountry,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      creditLimit: creditLimit ?? this.creditLimit,
      leadTimeDays: leadTimeDays ?? this.leadTimeDays,
      taxId: taxId ?? this.taxId,
      crNumber: crNumber ?? this.crNumber,
      location: location ?? this.location,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      offloadingGate: offloadingGate ?? this.offloadingGate,
      plantReceivingSpecs: plantReceivingSpecs ?? this.plantReceivingSpecs,
      certifications: certifications ?? this.certifications,
      validationErrors: validationErrors ?? this.validationErrors,
      isDirty: isDirty ?? this.isDirty,
      isEdit: isEdit ?? this.isEdit,
      editingSupplierId: editingSupplierId ?? this.editingSupplierId,
    );
  }
}

class SupplierFormNotifier extends Notifier<SupplierFormState> {
  SupplierRepository get _repo => ref.read(supplierRepositoryProvider);

  @override
  SupplierFormState build() {
    return const SupplierFormState();
  }

  Future<void> initialize(String? supplierId) async {
    if (supplierId == null || supplierId == 'new') {
      state = const SupplierFormState(
        isEdit: false,
        editingSupplierId: null,
      );
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final supplier = await _repo.getSupplier(supplierId);
      final parsedPhone = parsePhoneWithCountry(supplier.phoneNumber);
      final parsedWhatsapp = parsePhoneWithCountry(supplier.whatsappNumber);
      state = SupplierFormState(
        isEdit: true,
        editingSupplierId: supplier.id,
        vendorCode: supplier.vendorCode.replaceAll('#', ''),
        lifecycleStatus: supplier.lifecycleStatus,
        companyName: supplier.companyName,
        category: supplier.categoryLabel.isNotEmpty
            ? supplier.categoryLabel
            : 'Raw Materials (Billets/Ingots 6063)',
        qualificationTier: supplier.qualificationTier,
        contactPerson: supplier.contactPerson,
        jobTitle: supplier.jobTitle,
        email: supplier.email,
        phoneCountry: parsedPhone.dialCode,
        phoneNumber: parsedPhone.localNumber,
        whatsappCountry: parsedWhatsapp.dialCode,
        whatsappNumber: parsedWhatsapp.localNumber,
        paymentTerms: supplier.paymentTerms,
        creditLimit: supplier.creditLimit,
        leadTimeDays: supplier.leadTimeDays,
        taxId: supplier.taxId,
        crNumber: supplier.crNumber,
        location: supplier.location,
        address: supplier.address.isNotEmpty ? supplier.address : supplier.location,
        city: supplier.city,
        country: supplier.country,
        currency: supplier.currency,
        notes: supplier.notes,
        offloadingGate: supplier.offloadingGate,
        plantReceivingSpecs: supplier.plantReceivingSpecs,
        certifications: supplier.certifications,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateField(String field, dynamic value) {
    final errors = Map<String, String>.from(state.validationErrors);
    errors.remove(field);

    switch (field) {
      case 'companyName':
        state = state.copyWith(companyName: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'contactPerson':
        state = state.copyWith(contactPerson: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'jobTitle':
        state = state.copyWith(jobTitle: value as String, isDirty: true);
        break;
      case 'email':
        state = state.copyWith(email: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'phoneCountry':
        state = state.copyWith(phoneCountry: value as String, isDirty: true);
        break;
      case 'phoneNumber':
        state = state.copyWith(phoneNumber: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'whatsappCountry':
        state = state.copyWith(whatsappCountry: value as String, isDirty: true);
        break;
      case 'whatsappNumber':
        state = state.copyWith(whatsappNumber: value as String, isDirty: true);
        break;
      case 'lifecycleStatus':
        state = state.copyWith(lifecycleStatus: value as String, isDirty: true);
        break;
      case 'category':
        state = state.copyWith(category: value as String, isDirty: true);
        break;
      case 'qualificationTier':
        state = state.copyWith(qualificationTier: value as String, isDirty: true);
        break;
      case 'paymentTerms':
        state = state.copyWith(paymentTerms: value as String, isDirty: true);
        break;
      case 'creditLimit':
        state = state.copyWith(creditLimit: (value as num).toDouble(), isDirty: true);
        break;
      case 'leadTimeDays':
        state = state.copyWith(leadTimeDays: (value as num).toInt(), isDirty: true);
        break;
      case 'taxId':
        state = state.copyWith(taxId: value as String, isDirty: true);
        break;
      case 'crNumber':
        state = state.copyWith(crNumber: value as String, isDirty: true);
        break;
      case 'location':
        state = state.copyWith(location: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'address':
        state = state.copyWith(address: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'city':
        state = state.copyWith(city: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'country':
        state = state.copyWith(country: value as String, isDirty: true, validationErrors: errors);
        break;
      case 'currency':
        state = state.copyWith(currency: value as String, isDirty: true);
        break;
      case 'notes':
        state = state.copyWith(notes: value as String, isDirty: true);
        break;
      case 'offloadingGate':
        state = state.copyWith(offloadingGate: value as String, isDirty: true);
        break;
    }
  }

  void toggleSpec(String spec) {
    final current = List<String>.from(state.plantReceivingSpecs);
    if (current.contains(spec)) {
      current.remove(spec);
    } else {
      current.add(spec);
    }
    state = state.copyWith(plantReceivingSpecs: current, isDirty: true);
  }

  void toggleCertification(String cert) {
    final current = List<String>.from(state.certifications);
    if (current.contains(cert)) {
      current.remove(cert);
    } else {
      current.add(cert);
    }
    state = state.copyWith(certifications: current, isDirty: true);
  }

  void saveDraft() {
    state = state.copyWith(isDraftSaved: true);
  }

  bool validate() {
    final errors = <String, String>{};

    if (state.companyName.trim().isEmpty) {
      errors['companyName'] = 'Company / Smelter legal name is required';
    }

    if (state.contactPerson.trim().isEmpty) {
      errors['contactPerson'] = 'Liaison contact name is required';
    }

    if (state.email.trim().isEmpty) {
      errors['email'] = 'Invoicing email is required';
    } else if (!state.email.contains('@') || !state.email.contains('.')) {
      errors['email'] = 'Valid corporate email address required';
    }

    if (state.phoneNumber.trim().isEmpty) {
      errors['phoneNumber'] = 'Primary phone number is required';
    }

    final effectiveLocation = _composeLocation();
    if (effectiveLocation.isEmpty) {
      errors['location'] = 'Smelter yard location is required';
    }

    state = state.copyWith(validationErrors: errors);
    return errors.isEmpty;
  }

  String _composeLocation() {
    final parts = [state.address.trim(), state.city.trim(), state.country.trim()]
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return state.location.trim();
  }

  Future<Supplier?> submit() async {
    if (!validate()) {
      return null;
    }

    state = state.copyWith(isSaving: true, error: null);

    try {
      final fullPhone = formatPhoneNumber(state.phoneCountry, state.phoneNumber);
      final fullWhatsapp = formatPhoneNumber(state.whatsappCountry, state.whatsappNumber);
      final composedLocation = _composeLocation();
      final taxIdClean = state.taxId.trim();

      final meta = SupplierMeta(
        code: state.vendorCode.trim().isNotEmpty ? state.vendorCode.trim() : null,
        category: state.category,
        tier: state.qualificationTier,
        status: state.lifecycleStatus,
        liaisonName: state.contactPerson.trim(),
        phone: fullPhone.isNotEmpty ? fullPhone : null,
        whatsapp: fullWhatsapp.isNotEmpty ? fullWhatsapp : null,
        jobTitle: state.jobTitle.trim().isNotEmpty ? state.jobTitle.trim() : null,
        address: state.address.trim().isNotEmpty ? state.address.trim() : null,
        city: state.city.trim().isNotEmpty ? state.city.trim() : null,
        country: state.country.trim().isNotEmpty ? state.country.trim() : null,
        offloadingSpecs: state.plantReceivingSpecs,
        creditLimit: state.creditLimit > 0 ? state.creditLimit : null,
        terms: state.paymentTerms,
        leadTimeDays: state.leadTimeDays,
        taxId: taxIdClean.isNotEmpty ? taxIdClean : null,
        vatNumber: taxIdClean.isNotEmpty ? taxIdClean : null,
        crNumber: state.crNumber.trim().isNotEmpty ? state.crNumber.trim() : null,
        currency: state.currency.trim().isNotEmpty ? state.currency.trim() : null,
        standards: state.certifications,
        notes: state.notes.trim().isNotEmpty ? state.notes.trim() : null,
      );

      final payload = {
        'companyName': state.companyName.trim(),
        'firstName': state.companyName.trim(),
        'contactPerson': state.contactPerson.trim(),
        'lastName': state.contactPerson.trim(),
        'jobTitle': state.jobTitle.trim(),
        'email': state.email.trim(),
        'phoneNumber': fullPhone,
        'phone': fullPhone,
        'whatsappNumber': fullWhatsapp,
        'location': composedLocation,
        'address': state.address.trim(),
        'city': state.city.trim(),
        'country': state.country.trim(),
        'currency': state.currency.trim(),
        'notes': state.notes.trim(),
        'description': meta.toJsonString(),
        'category': state.category.toLowerCase().contains('billet')
            ? 'billet'
            : state.category.toLowerCase().contains('chem') || state.category.toLowerCase().contains('finish')
                ? 'chemical'
                : 'hardware',
        'categoryLabel': state.category,
        'qualificationTier': state.qualificationTier,
        'lifecycleStatus': state.lifecycleStatus,
        'paymentTerms': state.paymentTerms,
        'creditLimit': state.creditLimit,
        'leadTimeDays': state.leadTimeDays,
        'taxId': taxIdClean,
        'vatNumber': taxIdClean,
        'crNumber': state.crNumber.trim(),
        'offloadingGate': state.offloadingGate,
        'plantReceivingSpecs': state.plantReceivingSpecs,
        'certifications': state.certifications,
      };

      Supplier result;
      if (state.isEdit && state.editingSupplierId != null) {
        result = await _repo.updateSupplier(state.editingSupplierId!, payload);
      } else {
        result = await _repo.createSupplier(payload);
      }

      // Refresh list in supplierProvider
      ref.read(supplierProvider.notifier).loadSuppliers();

      state = state.copyWith(isSaving: false, isDirty: false);
      return result;
    } catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
      return null;
    }
  }
}

final supplierFormProvider = NotifierProvider<SupplierFormNotifier, SupplierFormState>(SupplierFormNotifier.new);
