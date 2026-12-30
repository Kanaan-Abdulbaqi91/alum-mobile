import 'customer_meta.dart';

class Customer {
  final String id;
  final String accountNumber;
  final String companyName;
  final String firstName;
  final String lastName;
  final String? tier; // 'VIP', 'Tier 1', etc.
  final String status; // 'active', 'credit_hold', 'inactive'
  final String email;
  final String phoneNumber;
  final String whatsappNumber;
  final String phoneCountry;
  final String whatsappCountry;
  final String location;
  final String country;
  final String postalCode;
  final double creditLimit;
  final double creditExposure;
  final String paymentTerms; // 'Net 30', 'Net 45', 'Net 60', 'Key Procurement', 'PDC 45 Days'
  final int activeOrdersCount;
  final String activeOrdersSummary;
  final String contactName;
  final String contactRole;
  final String enterpriseType; // 'corporate', 'factory', 'manufacturing', 'domain'
  final String crNumber;
  final String vatNumber;
  final String deliveryAddress;
  final String deliveryZone;
  final String handlingInstructions;
  final List<String> specialties;
  final String accountManager;
  final String clientType; // 'corporate' or 'fabricator'
  final String? logoUrl;

  const Customer({
    required this.id,
    this.accountNumber = '',
    this.companyName = '',
    this.firstName = '',
    this.lastName = '',
    this.tier,
    this.status = 'active',
    this.email = '',
    this.phoneNumber = '',
    this.whatsappNumber = '',
    this.phoneCountry = '',
    this.whatsappCountry = '',
    this.location = '',
    this.country = '',
    this.postalCode = '',
    this.creditLimit = 0.0,
    this.creditExposure = 0.0,
    this.paymentTerms = 'Net 30',
    this.activeOrdersCount = 0,
    this.activeOrdersSummary = '',
    this.contactName = '',
    this.contactRole = '',
    this.enterpriseType = 'corporate',
    this.crNumber = '',
    this.vatNumber = '',
    this.deliveryAddress = '',
    this.deliveryZone = '',
    this.handlingInstructions = '',
    this.specialties = const [],
    this.accountManager = 'Marcus Chen',
    this.clientType = 'corporate',
    this.logoUrl,
  });

  static String _parseString(dynamic value, [dynamic fallback]) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (fallback is String && fallback.trim().isNotEmpty) return fallback.trim();
    if (value is Map && value.containsKey('name')) {
      return value['name']?.toString().trim() ?? '';
    }
    if (fallback is Map && fallback.containsKey('name')) {
      return fallback['name']?.toString().trim() ?? '';
    }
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

  factory Customer.fromJson(Map<String, dynamic> json) {
    final meta = CustomerMeta.parse(json['description']?.toString());
    final rawFirst = json['firstName'] ?? json['first_name'];
    final rawLast = json['lastName'] ?? json['last_name'];
    final rawName = json['companyName'] ?? json['company_name'] ?? json['name'] ?? meta.companyName;

    String first = _parseString(rawFirst);
    String last = _parseString(rawLast);
    String compName = _parseString(rawName);

    if (compName.isEmpty && (first.isNotEmpty || last.isNotEmpty)) {
      compName = '$first $last'.trim();
    } else if (compName.isEmpty && meta.companyName != null && meta.companyName!.isNotEmpty) {
      compName = meta.companyName!;
    } else if (compName.isNotEmpty && first.isEmpty) {
      final parts = compName.trim().split(' ');
      first = parts.first;
      if (parts.length > 1 && last.isEmpty) {
        last = parts.sublist(1).join(' ');
      }
    }

    final specialtiesRaw = json['specialties'];
    List<String> specialties = [];
    if (specialtiesRaw is List && specialtiesRaw.isNotEmpty) {
      specialties = specialtiesRaw.map((e) => e.toString()).toList();
    } else if (meta.specialties.isNotEmpty) {
      specialties = meta.specialties;
    }

    final liaisonFromMeta = '${meta.firstName ?? ''} ${meta.lastName ?? ''}'.trim();
    final contactNameResolved = _parseString(
      json['contactName'] ?? json['contact_name'],
      liaisonFromMeta.isNotEmpty ? liaisonFromMeta : last,
    );

    final rawStatus = _parseString(json['status'], meta.status ?? 'active').toLowerCase();

    return Customer(
      id: json['id']?.toString() ?? '',
      accountNumber: _parseString(json['accountNumber'] ?? json['account_number'] ?? json['code']),
      companyName: compName,
      firstName: first,
      lastName: last,
      tier: json['tier']?.toString() ?? meta.priceTier,
      status: rawStatus,
      email: (json['email'] ?? '')?.toString().trim() ?? '',
      phoneNumber: _parseString(json['phoneNumber'] ?? json['phone_number'] ?? json['phone'], meta.phone),
      whatsappNumber: _parseString(json['whatsappNumber'] ?? json['whatsapp_number'] ?? json['whatsapp'], meta.whatsapp),
      phoneCountry: _parseString(json['phoneCountry'] ?? json['phone_country'], meta.phoneCountry),
      whatsappCountry: _parseString(json['whatsappCountry'] ?? json['whatsapp_country'], meta.whatsappCountry),
      location: _parseString(json['location'], json['location_name'] ?? json['locationName'] ?? meta.city),
      country: _parseString(json['country'], meta.country),
      postalCode: _parseString(json['postalCode'] ?? json['postal_code'], meta.postalCode),
      creditLimit: _parseDouble(json['creditLimit'] ?? json['credit_limit'], meta.creditLimit ?? 0.0),
      creditExposure: _parseDouble(json['creditExposure'] ?? json['credit_exposure'] ?? json['currentBalance'] ?? json['balance']),
      paymentTerms: _parseString(json['paymentTerms'] ?? json['payment_terms'], meta.creditTerms ?? 'Net 30'),
      activeOrdersCount: _parseInt(json['activeOrdersCount'] ?? json['active_orders_count']),
      activeOrdersSummary: _parseString(json['activeOrdersSummary'] ?? json['active_orders_summary']),
      contactName: contactNameResolved,
      contactRole: _parseString(json['contactRole'] ?? json['contact_role'], meta.jobTitle),
      enterpriseType: _parseString(json['enterpriseType'] ?? json['enterprise_type'], meta.category ?? 'corporate'),
      crNumber: _parseString(json['crNumber'] ?? json['cr_number'], meta.crNumber),
      vatNumber: _parseString(json['vatNumber'] ?? json['vat_number'], meta.vatNumber),
      deliveryAddress: _parseString(json['deliveryAddress'] ?? json['delivery_address'] ?? json['address'], meta.address),
      deliveryZone: _parseString(json['deliveryZone'] ?? json['delivery_zone'], meta.city),
      handlingInstructions: _parseString(json['handlingInstructions'] ?? json['handling_instructions'], meta.offloadingDirectives),
      specialties: specialties,
      accountManager: _parseString(json['accountManager'] ?? json['account_manager'], meta.accountManager ?? 'Marcus Chen'),
      clientType: _parseString(json['clientType'] ?? json['client_type'], 'corporate'),
      logoUrl: json['logoUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountNumber': accountNumber,
      'companyName': companyName,
      'firstName': firstName,
      'lastName': lastName,
      if (tier != null) 'tier': tier,
      'status': status,
      'email': email,
      'phoneNumber': phoneNumber,
      'whatsappNumber': whatsappNumber,
      'phoneCountry': phoneCountry,
      'whatsappCountry': whatsappCountry,
      'location': location,
      'country': country,
      'postalCode': postalCode,
      'creditLimit': creditLimit,
      'creditExposure': creditExposure,
      'paymentTerms': paymentTerms,
      'activeOrdersCount': activeOrdersCount,
      'activeOrdersSummary': activeOrdersSummary,
      'contactName': contactName,
      'contactRole': contactRole,
      'enterpriseType': enterpriseType,
      'crNumber': crNumber,
      'vatNumber': vatNumber,
      'deliveryAddress': deliveryAddress,
      'deliveryZone': deliveryZone,
      'handlingInstructions': handlingInstructions,
      'specialties': specialties,
      'accountManager': accountManager,
      'clientType': clientType,
      if (logoUrl != null) 'logoUrl': logoUrl,
    };
  }

  Customer copyWith({
    String? id,
    String? accountNumber,
    String? companyName,
    String? firstName,
    String? lastName,
    String? tier,
    String? status,
    String? email,
    String? phoneNumber,
    String? whatsappNumber,
    String? phoneCountry,
    String? whatsappCountry,
    String? location,
    String? country,
    String? postalCode,
    double? creditLimit,
    double? creditExposure,
    String? paymentTerms,
    int? activeOrdersCount,
    String? activeOrdersSummary,
    String? contactName,
    String? contactRole,
    String? enterpriseType,
    String? crNumber,
    String? vatNumber,
    String? deliveryAddress,
    String? deliveryZone,
    String? handlingInstructions,
    List<String>? specialties,
    String? accountManager,
    String? clientType,
    String? logoUrl,
  }) {
    return Customer(
      id: id ?? this.id,
      accountNumber: accountNumber ?? this.accountNumber,
      companyName: companyName ?? this.companyName,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      tier: tier ?? this.tier,
      status: status ?? this.status,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      phoneCountry: phoneCountry ?? this.phoneCountry,
      whatsappCountry: whatsappCountry ?? this.whatsappCountry,
      location: location ?? this.location,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      creditLimit: creditLimit ?? this.creditLimit,
      creditExposure: creditExposure ?? this.creditExposure,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      activeOrdersCount: activeOrdersCount ?? this.activeOrdersCount,
      activeOrdersSummary: activeOrdersSummary ?? this.activeOrdersSummary,
      contactName: contactName ?? this.contactName,
      contactRole: contactRole ?? this.contactRole,
      enterpriseType: enterpriseType ?? this.enterpriseType,
      crNumber: crNumber ?? this.crNumber,
      vatNumber: vatNumber ?? this.vatNumber,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryZone: deliveryZone ?? this.deliveryZone,
      handlingInstructions: handlingInstructions ?? this.handlingInstructions,
      specialties: specialties ?? this.specialties,
      accountManager: accountManager ?? this.accountManager,
      clientType: clientType ?? this.clientType,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  String get fullName {
    if (companyName.trim().isNotEmpty) return companyName.trim();
    final name = '$firstName $lastName'.trim();
    return name.isNotEmpty ? name : (email.isNotEmpty ? email : 'Customer #$id');
  }

  String get initials {
    if (companyName.trim().isNotEmpty) {
      final words = companyName.trim().split(RegExp(r'\s+'));
      if (words.length > 1) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      }
      return words[0].substring(0, words[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    final res = '$f$l'.toUpperCase();
    if (res.isNotEmpty) return res;
    if (email.isNotEmpty) return email[0].toUpperCase();
    return 'C';
  }

  double get utilizationPercent {
    if (creditLimit <= 0) return 0.0;
    final ratio = (creditExposure / creditLimit) * 100;
    return ratio.clamp(0.0, 100.0);
  }

  bool get isCreditHold {
    return status.toLowerCase() == 'credit_hold' ||
        status.toLowerCase() == 'hold' ||
        (creditLimit > 0 && creditExposure >= creditLimit);
  }

  bool get isVip {
    if (tier == null) return false;
    final t = tier!.trim().toLowerCase();
    return t == 'vip' || t == 'tier 1' || t.contains('vip') || t.contains('tier-1');
  }

  String get displayAccountNumber {
    if (accountNumber.isNotEmpty) {
      return accountNumber.startsWith('#') ? accountNumber : '#$accountNumber';
    }
    return '#CUST-${id.padLeft(3, '0')}';
  }
}
