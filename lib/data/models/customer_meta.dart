import 'dart:convert';

/// Structured metadata stored as JSON inside `customers.description` by the
/// alum-store web app (CreateCustomerPage.tsx / EditCustomerPage.tsx).
/// Supports backward-compatible parsing of legacy mobile pipe-delimited strings.
class CustomerMeta {
  final String? companyName;
  final String? category;
  final String? firstName;
  final String? lastName;
  final String? jobTitle;
  final String? phone;
  final String? whatsapp;
  final String? phoneCountry;
  final String? whatsappCountry;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? crNumber;
  final String? vatNumber;
  final String? creditTerms;
  final double? creditLimit;
  final String? priceTier;
  final String? accountManager;
  final List<String> specialties;
  final String? offloadingDirectives;
  final String? status;
  final String? rawDescription;

  const CustomerMeta({
    this.companyName,
    this.category,
    this.firstName,
    this.lastName,
    this.jobTitle,
    this.phone,
    this.whatsapp,
    this.phoneCountry,
    this.whatsappCountry,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    this.crNumber,
    this.vatNumber,
    this.creditTerms,
    this.creditLimit,
    this.priceTier,
    this.accountManager,
    this.specialties = const [],
    this.offloadingDirectives,
    this.status,
    this.rawDescription,
  });

  static double? _parseNum(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    final cleaned = val.toString().replaceAll(RegExp(r'[^0-9.-]'), '');
    return double.tryParse(cleaned);
  }

  /// Parses Web JSON, legacy mobile pipe-delimited text, or plain text.
  factory CustomerMeta.parse(String? description) {
    if (description == null || description.trim().isEmpty) {
      return const CustomerMeta();
    }
    final trimmed = description.trim();

    // 1. Canonical Web JSON
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          final rawSpecs = map['specialties'];
          final specs = rawSpecs is List
              ? rawSpecs.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
              : const <String>[];
          return CustomerMeta(
            companyName: map['companyName']?.toString(),
            category: map['category']?.toString(),
            firstName: map['firstName']?.toString(),
            lastName: map['lastName']?.toString(),
            jobTitle: map['jobTitle']?.toString(),
            phone: map['phone']?.toString(),
            whatsapp: map['whatsapp']?.toString(),
            phoneCountry: map['phoneCountry']?.toString(),
            whatsappCountry: map['whatsappCountry']?.toString(),
            address: map['address']?.toString(),
            city: map['city']?.toString(),
            country: map['country']?.toString(),
            postalCode: map['postalCode']?.toString(),
            crNumber: map['crNumber']?.toString(),
            vatNumber: map['vatNumber']?.toString(),
            creditTerms: map['creditTerms']?.toString(),
            creditLimit: _parseNum(map['creditLimit']),
            priceTier: map['priceTier']?.toString(),
            accountManager: map['accountManager']?.toString(),
            specialties: specs,
            offloadingDirectives: map['offloadingDirectives']?.toString(),
            status: map['status']?.toString(),
          );
        }
      } catch (_) {
        // Fall through to legacy/plain parser
      }
    }

    // 2. Legacy Mobile Pipe-Delimited String
    if (trimmed.contains('|')) {
      String? company;
      String? cr;
      String? vat;
      String? phone;
      String? terms;
      double? credit;
      List<String> specs = const [];

      final segments = trimmed.split('|').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      for (int i = 0; i < segments.length; i++) {
        final seg = segments[i];
        final lower = seg.toLowerCase();
        if (lower.startsWith('cr:')) {
          cr = seg.substring(3).trim();
        } else if (lower.startsWith('vat:')) {
          vat = seg.substring(4).trim();
        } else if (lower.startsWith('phone:')) {
          phone = seg.substring(6).trim();
        } else if (lower.startsWith('terms:')) {
          terms = seg.substring(6).trim();
        } else if (lower.startsWith('credit:')) {
          credit = _parseNum(seg.substring(7));
        } else if (lower.startsWith('specs:')) {
          specs = seg
              .substring(6)
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
        } else if (i == 0 && !seg.contains(':')) {
          company = seg;
        }
      }

      return CustomerMeta(
        companyName: company,
        crNumber: cr,
        vatNumber: vat,
        phone: phone,
        creditTerms: terms,
        creditLimit: credit,
        specialties: specs,
        rawDescription: trimmed,
      );
    }

    // 3. Plain text fallback
    return CustomerMeta(rawDescription: trimmed);
  }

  Map<String, dynamic> toJson() {
    return {
      if (companyName != null && companyName!.isNotEmpty) 'companyName': companyName,
      if (category != null && category!.isNotEmpty) 'category': category,
      if (firstName != null && firstName!.isNotEmpty) 'firstName': firstName,
      if (lastName != null && lastName!.isNotEmpty) 'lastName': lastName,
      if (jobTitle != null && jobTitle!.isNotEmpty) 'jobTitle': jobTitle,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (whatsapp != null && whatsapp!.isNotEmpty) 'whatsapp': whatsapp,
      if (phoneCountry != null && phoneCountry!.isNotEmpty) 'phoneCountry': phoneCountry,
      if (whatsappCountry != null && whatsappCountry!.isNotEmpty) 'whatsappCountry': whatsappCountry,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (country != null && country!.isNotEmpty) 'country': country,
      if (postalCode != null && postalCode!.isNotEmpty) 'postalCode': postalCode,
      if (crNumber != null && crNumber!.isNotEmpty) 'crNumber': crNumber,
      if (vatNumber != null && vatNumber!.isNotEmpty) 'vatNumber': vatNumber,
      if (creditTerms != null && creditTerms!.isNotEmpty) 'creditTerms': creditTerms,
      if (creditLimit != null) 'creditLimit': creditLimit,
      if (priceTier != null && priceTier!.isNotEmpty) 'priceTier': priceTier,
      if (accountManager != null && accountManager!.isNotEmpty) 'accountManager': accountManager,
      if (specialties.isNotEmpty) 'specialties': specialties,
      if (offloadingDirectives != null && offloadingDirectives!.isNotEmpty)
        'offloadingDirectives': offloadingDirectives,
      if (status != null && status!.isNotEmpty) 'status': status,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  String toJsonString() => jsonEncode(toJson());
}
