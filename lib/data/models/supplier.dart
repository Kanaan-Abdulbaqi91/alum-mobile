import 'supplier_meta.dart';

class Supplier {
  final String id;
  final String vendorCode;
  final String companyName;
  final String contactPerson;
  final String jobTitle;
  final String email;
  final String phoneNumber;
  final String whatsappNumber;
  final String location;
  final String address;
  final String city;
  final String country;
  final String currency;
  final String notes;
  final String description;
  final String category; // 'billet', 'chemical', 'hardware', 'films', 'logistics'
  final String categoryLabel; // 'Billet Foundry', 'Chemical & Powder', etc.
  final String qualificationTier; // 'Primary', 'Contracted', 'Critical Material Reserve', 'Active'
  final String lifecycleStatus; // 'Active (Approved)', 'Pending Audit', etc.
  final String paymentTerms; // 'Net 30 Days', 'Net 60 Days', etc.
  final double creditLimit;
  final int leadTimeDays;
  final String leadTimeDescription;
  final String taxId;
  final String crNumber;
  final String offloadingGate;
  final List<String> plantReceivingSpecs;
  final List<String> certifications;
  final String qaScore;
  final String specimenAssay;
  final String activeInboundText;
  final String productScope;
  final String? stockWarning;
  final double? stockPercentage;
  final String? heroImageUrl;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Supplier({
    required this.id,
    this.vendorCode = '',
    required this.companyName,
    this.contactPerson = '',
    this.jobTitle = '',
    required this.email,
    this.phoneNumber = '',
    this.whatsappNumber = '',
    required this.location,
    this.address = '',
    this.city = '',
    this.country = '',
    this.currency = '',
    this.notes = '',
    this.description = '',
    this.category = 'billet',
    this.categoryLabel = 'Billet Foundry',
    this.qualificationTier = 'Primary',
    this.lifecycleStatus = 'Active (Approved)',
    this.paymentTerms = 'Net 30 Days',
    this.creditLimit = 250000.0,
    this.leadTimeDays = 3,
    this.leadTimeDescription = 'Direct melt-to-billet cycle',
    this.taxId = '',
    this.crNumber = '',
    this.offloadingGate = 'Primary Offloading Gate 02 (Heavy Haul)',
    this.plantReceivingSpecs = const [
      'Forklift Side-Load',
      'Tarped Trucks Only',
      '6.5m Overhead Crane Clearance',
    ],
    this.certifications = const ['ISO 9001 / EN 755 Certified'],
    this.qaScore = '99.8% QA',
    this.specimenAssay = 'Specimen #SPC-6063-B · 99.8% Pure',
    this.activeInboundText = '',
    this.productScope = '',
    this.stockWarning,
    this.stockPercentage,
    this.heroImageUrl,
    this.isVerified = true,
    this.createdAt,
    this.updatedAt,
  });

  // Backward compatibility getters
  String get firstName => companyName;
  String get lastName => contactPerson;
  String? get tier => qualificationTier;

  String get initials {
    final parts = companyName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return companyName.isNotEmpty ? companyName[0].toUpperCase() : 'VN';
  }

  String get certificationsText => certifications.join(', ');

  String get leadTimeDisplay => '$leadTimeDays ${leadTimeDays == 1 ? "DAY" : "DAYS"}';

  static String _parseString(dynamic value, [dynamic fallback]) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (fallback is String && fallback.trim().isNotEmpty) return fallback.trim();
    return '';
  }

  static double _parseDouble(dynamic value, [double fallback = 0.0]) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9.-]'), '');
      return double.tryParse(cleaned) ?? fallback;
    }
    return fallback;
  }

  static int _parseInt(dynamic value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is num) return value.toInt();
    if (value is String) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9-]'), '');
      return int.tryParse(cleaned) ?? fallback;
    }
    return fallback;
  }

  static List<String> _parseList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      if (value.contains(';')) {
        return value.split(';').map((e) => e.trim()).where((s) => s.isNotEmpty).toList();
      }
      if (value.contains(',')) {
        return value.split(',').map((e) => e.trim()).where((s) => s.isNotEmpty).toList();
      }
      return [value.trim()];
    }
    return [];
  }

  factory Supplier.fromJson(Map<String, dynamic> json) {
    final meta = SupplierMeta.parse(json['description']?.toString());
    final rawFirst = json['firstName'] ?? json['first_name'];
    final rawLast = json['lastName'] ?? json['last_name'];
    final rawCompany = json['companyName'] ?? json['company_name'] ?? json['name'];

    final company = _parseString(rawCompany, _parseString(rawFirst, 'Supplier'));
    final contact = _parseString(
      rawLast,
      _parseString(json['contactPerson'] ?? json['contact_person'], meta.liaisonName),
    );

    final catSource = _parseString(json['category'], meta.category ?? 'billet');
    final cat = catSource.toLowerCase();
    String catLabel = _parseString(json['categoryLabel'] ?? json['category_label'], meta.category);
    if (catLabel.isEmpty) {
      if (cat.contains('chem') || cat.contains('paint') || cat.contains('powder')) {
        catLabel = 'Chemical & Powder';
      } else if (cat.contains('hard') || cat.contains('insulat')) {
        catLabel = 'Hardware & Insulators';
      } else if (cat.contains('film') || cat.contains('tape') || cat.contains('pack')) {
        catLabel = 'Protective Films & Tapes';
      } else if (cat.contains('logist') || cat.contains('freight')) {
        catLabel = 'Multimodal Logistics';
      } else {
        catLabel = 'Billet Foundry';
      }
    }

    final parsedSpecs = _parseList(
      json['plantReceivingSpecs'] ?? json['plant_receiving_specs'] ?? meta.offloadingSpecs,
    );
    final parsedCerts = _parseList(json['certifications'] ?? meta.standards);

    final resolvedAddress = _parseString(json['address'], meta.address);
    final resolvedCity = _parseString(json['city'], meta.city);
    final resolvedCountry = _parseString(json['country'], meta.country);
    final composedMetaLocation = [resolvedAddress, resolvedCity, resolvedCountry]
        .where((s) => s.isNotEmpty)
        .join(', ');

    return Supplier(
      id: _parseString(json['id'], 'vnd-${DateTime.now().millisecondsSinceEpoch}'),
      vendorCode: _parseString(json['vendorCode'] ?? json['vendor_code'], meta.code ?? '#VND-101'),
      companyName: company,
      contactPerson: contact,
      jobTitle: _parseString(json['jobTitle'] ?? json['job_title'], meta.jobTitle ?? 'Procurement Liaison'),
      email: _parseString(json['email'], 'orders@supplier.com'),
      phoneNumber: _parseString(json['phoneNumber'] ?? json['phone_number'] ?? json['phone'], meta.phone),
      whatsappNumber: _parseString(json['whatsappNumber'] ?? json['whatsapp_number'] ?? json['whatsapp'], meta.whatsapp),
      location: _parseString(json['location'], composedMetaLocation.isNotEmpty ? composedMetaLocation : 'Industrial Zone'),
      address: resolvedAddress,
      city: resolvedCity,
      country: resolvedCountry,
      currency: _parseString(json['currency'], meta.currency),
      notes: _parseString(json['notes'], meta.notes),
      description: _parseString(json['description']),
      category: cat,
      categoryLabel: catLabel,
      qualificationTier: _parseString(json['qualificationTier'] ?? json['qualification_tier'] ?? json['tier'], meta.tier ?? 'Primary'),
      lifecycleStatus: _parseString(json['lifecycleStatus'] ?? json['lifecycle_status'] ?? json['status'], meta.status ?? 'Active (Approved)'),
      paymentTerms: _parseString(json['paymentTerms'] ?? json['payment_terms'], meta.terms ?? 'Net 30 Days'),
      creditLimit: _parseDouble(json['creditLimit'] ?? json['credit_limit'], meta.creditLimit ?? 0.0),
      leadTimeDays: _parseInt(json['leadTimeDays'] ?? json['lead_time_days'], meta.leadTimeDays ?? 3),
      leadTimeDescription: _parseString(json['leadTimeDescription'] ?? json['lead_time_description'], 'Direct melt-to-billet cycle'),
      taxId: _parseString(json['taxId'] ?? json['tax_id'] ?? json['vatNumber'] ?? json['vat_number'], meta.vatNumber ?? meta.taxId),
      crNumber: _parseString(json['crNumber'] ?? json['cr_number'], meta.crNumber),
      offloadingGate: _parseString(json['offloadingGate'] ?? json['offloading_gate'], 'Primary Offloading Gate 02 (Heavy Haul)'),
      plantReceivingSpecs: parsedSpecs.isNotEmpty ? parsedSpecs : const [
        'Forklift Side-Load',
        'Tarped Trucks Only',
        '6.5m Overhead Crane Clearance',
      ],
      certifications: parsedCerts.isNotEmpty ? parsedCerts : const ['ISO 9001 / EN 755 Certified'],
      qaScore: _parseString(json['qaScore'] ?? json['qa_score'], '99.8% QA'),
      specimenAssay: _parseString(json['specimenAssay'] ?? json['specimen_assay'], 'Specimen #SPC-6063-B · 99.8% Pure'),
      activeInboundText: _parseString(json['activeInboundText'] ?? json['active_inbound_text']),
      productScope: _parseString(json['productScope'] ?? json['product_scope']),
      stockWarning: json['stockWarning'] as String? ?? json['stock_warning'] as String?,
      stockPercentage: json['stockPercentage'] != null ? _parseDouble(json['stockPercentage']) : (json['stock_percentage'] != null ? _parseDouble(json['stock_percentage']) : null),
      heroImageUrl: json['heroImageUrl'] as String? ?? json['hero_image_url'] as String?,
      isVerified: (json['isVerified'] ?? json['is_verified'] ?? meta.verified ?? true) as bool,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'vendorCode': vendorCode,
    'companyName': companyName,
    'contactPerson': contactPerson,
    'jobTitle': jobTitle,
    'email': email,
    'phoneNumber': phoneNumber,
    'whatsappNumber': whatsappNumber,
    'location': location,
    'address': address,
    'city': city,
    'country': country,
    'currency': currency,
    'notes': notes,
    'description': description,
    'category': category,
    'categoryLabel': categoryLabel,
    'qualificationTier': qualificationTier,
    'lifecycleStatus': lifecycleStatus,
    'paymentTerms': paymentTerms,
    'creditLimit': creditLimit,
    'leadTimeDays': leadTimeDays,
    'leadTimeDescription': leadTimeDescription,
    'taxId': taxId,
    'crNumber': crNumber,
    'offloadingGate': offloadingGate,
    'plantReceivingSpecs': plantReceivingSpecs,
    'certifications': certifications,
    'qaScore': qaScore,
    'specimenAssay': specimenAssay,
    'activeInboundText': activeInboundText,
    'productScope': productScope,
    'stockWarning': stockWarning,
    'stockPercentage': stockPercentage,
    'heroImageUrl': heroImageUrl,
    'isVerified': isVerified,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  /// Serializes into the exact payload expected by POST /api/suppliers & PUT /api/suppliers/:id
  Map<String, dynamic> toApiJson() {
    final meta = SupplierMeta(
      code: vendorCode.isNotEmpty ? vendorCode : null,
      category: categoryLabel.isNotEmpty ? categoryLabel : category,
      tier: qualificationTier.isNotEmpty ? qualificationTier : null,
      status: lifecycleStatus,
      liaisonName: contactPerson.isNotEmpty ? contactPerson : null,
      phone: phoneNumber.isNotEmpty ? phoneNumber : null,
      whatsapp: whatsappNumber.isNotEmpty ? whatsappNumber : null,
      jobTitle: jobTitle.isNotEmpty ? jobTitle : null,
      address: address.isNotEmpty ? address : null,
      city: city.isNotEmpty ? city : null,
      country: country.isNotEmpty ? country : null,
      offloadingSpecs: plantReceivingSpecs,
      creditLimit: creditLimit > 0 ? creditLimit : null,
      terms: paymentTerms.isNotEmpty ? paymentTerms : null,
      leadTimeDays: leadTimeDays,
      taxId: taxId.isNotEmpty ? taxId : null,
      vatNumber: taxId.isNotEmpty ? taxId : null,
      crNumber: crNumber.isNotEmpty ? crNumber : null,
      currency: currency.isNotEmpty ? currency : null,
      standards: certifications,
      notes: notes.isNotEmpty ? notes : null,
      verified: isVerified,
    );
    return {
      'firstName': companyName,
      'lastName': contactPerson.isNotEmpty ? contactPerson : 'Operations Liaison',
      'email': email,
      'location': location,
      'description': meta.toJsonString(),
    };
  }

  Supplier copyWith({
    String? id,
    String? vendorCode,
    String? companyName,
    String? contactPerson,
    String? jobTitle,
    String? email,
    String? phoneNumber,
    String? whatsappNumber,
    String? location,
    String? address,
    String? city,
    String? country,
    String? currency,
    String? notes,
    String? description,
    String? category,
    String? categoryLabel,
    String? qualificationTier,
    String? lifecycleStatus,
    String? paymentTerms,
    double? creditLimit,
    int? leadTimeDays,
    String? leadTimeDescription,
    String? taxId,
    String? crNumber,
    String? offloadingGate,
    List<String>? plantReceivingSpecs,
    List<String>? certifications,
    String? qaScore,
    String? specimenAssay,
    String? activeInboundText,
    String? productScope,
    String? stockWarning,
    double? stockPercentage,
    String? heroImageUrl,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Supplier(
      id: id ?? this.id,
      vendorCode: vendorCode ?? this.vendorCode,
      companyName: companyName ?? this.companyName,
      contactPerson: contactPerson ?? this.contactPerson,
      jobTitle: jobTitle ?? this.jobTitle,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      location: location ?? this.location,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      description: description ?? this.description,
      category: category ?? this.category,
      categoryLabel: categoryLabel ?? this.categoryLabel,
      qualificationTier: qualificationTier ?? this.qualificationTier,
      lifecycleStatus: lifecycleStatus ?? this.lifecycleStatus,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      creditLimit: creditLimit ?? this.creditLimit,
      leadTimeDays: leadTimeDays ?? this.leadTimeDays,
      leadTimeDescription: leadTimeDescription ?? this.leadTimeDescription,
      taxId: taxId ?? this.taxId,
      crNumber: crNumber ?? this.crNumber,
      offloadingGate: offloadingGate ?? this.offloadingGate,
      plantReceivingSpecs: plantReceivingSpecs ?? this.plantReceivingSpecs,
      certifications: certifications ?? this.certifications,
      qaScore: qaScore ?? this.qaScore,
      specimenAssay: specimenAssay ?? this.specimenAssay,
      activeInboundText: activeInboundText ?? this.activeInboundText,
      productScope: productScope ?? this.productScope,
      stockWarning: stockWarning ?? this.stockWarning,
      stockPercentage: stockPercentage ?? this.stockPercentage,
      heroImageUrl: heroImageUrl ?? this.heroImageUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
