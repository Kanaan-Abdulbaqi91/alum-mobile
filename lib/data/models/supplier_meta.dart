import 'dart:convert';

/// Structured metadata stored as JSON inside `suppliers.description` by the
/// alum-store web app (CreateSupplierPage.tsx / EditSupplierPage.tsx / SuppliersPage.tsx).
/// Supports backward-compatible parsing of legacy mobile semicolon-delimited strings.
class SupplierMeta {
  final String? code;
  final String? category;
  final String? tier;
  final String? status; // Canonical: 'Active' | 'On Hold' | 'Inactive'
  final String? liaisonName;
  final String? phone;
  final String? whatsapp;
  final String? jobTitle;
  final String? languageJurisdiction;
  final String? address;
  final String? city;
  final String? country;
  final List<String> offloadingSpecs;
  final double? creditLimit;
  final String? terms;
  final String? leadTime;
  final int? leadTimeDays;
  final String? taxId;
  final String? vatNumber;
  final String? crNumber;
  final String? currency;
  final List<String> standards;
  final String? notes;
  final double? balance;
  final String? balanceStatus;
  final bool? verified;

  const SupplierMeta({
    this.code,
    this.category,
    this.tier,
    this.status,
    this.liaisonName,
    this.phone,
    this.whatsapp,
    this.jobTitle,
    this.languageJurisdiction,
    this.address,
    this.city,
    this.country,
    this.offloadingSpecs = const [],
    this.creditLimit,
    this.terms,
    this.leadTime,
    this.leadTimeDays,
    this.taxId,
    this.vatNumber,
    this.crNumber,
    this.currency,
    this.standards = const [],
    this.notes,
    this.balance,
    this.balanceStatus,
    this.verified,
  });

  static String normalizeStatus(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower.contains('hold') || lower.contains('review') || lower.contains('pending')) {
      return 'On Hold';
    }
    if (lower.contains('suspend') || lower.contains('inactive')) {
      return 'Inactive';
    }
    return 'Active';
  }

  static List<String> normalizeOffloadingSpecs(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((e) {
      final s = e.toString().trim();
      final lower = s.toLowerCase();
      if (lower == 'sideforklift' || lower.contains('forklift')) return 'sideForklift';
      if (lower == 'tarpedflatbed' || lower.contains('tarp') || lower.contains('flatbed')) {
        return 'tarpedFlatbed';
      }
      if (lower == 'overheadcrane' || lower.contains('crane')) return 'overheadCrane';
      if (lower == 'taillift' || lower.contains('tail')) return 'tailLift';
      return s;
    }).where((s) => s.isNotEmpty).toList();
  }

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString().replaceAll(RegExp(r'[^0-9.-]'), ''));
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().replaceAll(RegExp(r'[^0-9-]'), ''));
  }

  factory SupplierMeta.parse(String? description) {
    if (description == null || description.trim().isEmpty) {
      return const SupplierMeta();
    }
    final trimmed = description.trim();

    // 1. Canonical Web JSON
    if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          final rawStandards = map['standards'];
          final standards = rawStandards is List
              ? rawStandards.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList()
              : const <String>[];
          return SupplierMeta(
            code: map['code']?.toString(),
            category: map['category']?.toString(),
            tier: map['tier']?.toString(),
            status: map['status'] != null ? normalizeStatus(map['status'].toString()) : null,
            liaisonName: map['liaisonName']?.toString(),
            phone: map['phone']?.toString(),
            whatsapp: map['whatsapp']?.toString(),
            jobTitle: map['jobTitle']?.toString(),
            languageJurisdiction: map['languageJurisdiction']?.toString(),
            address: map['address']?.toString(),
            city: map['city']?.toString(),
            country: map['country']?.toString(),
            offloadingSpecs: normalizeOffloadingSpecs(map['offloadingSpecs']),
            creditLimit: _parseDouble(map['creditLimit']),
            terms: map['terms']?.toString(),
            leadTime: map['leadTime']?.toString(),
            leadTimeDays: _parseInt(map['leadTimeDays'] ?? map['leadTime']),
            taxId: (map['taxId'] ?? map['vatNumber'])?.toString(),
            vatNumber: (map['vatNumber'] ?? map['taxId'])?.toString(),
            crNumber: map['crNumber']?.toString(),
            currency: map['currency']?.toString(),
            standards: standards,
            notes: map['notes']?.toString(),
            balance: _parseDouble(map['balance']),
            balanceStatus: map['balanceStatus']?.toString(),
            verified: map['verified'] is bool ? map['verified'] as bool : null,
          );
        }
      } catch (_) {}
    }

    // 2. Legacy Mobile Semicolon-Delimited Format
    if (trimmed.contains(';')) {
      final parts = trimmed.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      return SupplierMeta(
        tier: parts.isNotEmpty ? parts[0] : null,
        category: parts.length > 1 ? parts[1] : null,
        notes: parts.length > 2 ? parts.sublist(2).join('; ') : null,
      );
    }

    // 3. Plain text notes
    return SupplierMeta(notes: trimmed);
  }

  Map<String, dynamic> toJson() {
    return {
      if (code != null && code!.isNotEmpty) 'code': code,
      if (category != null && category!.isNotEmpty) 'category': category,
      if (tier != null && tier!.isNotEmpty) 'tier': tier,
      'status': normalizeStatus(status),
      if (liaisonName != null && liaisonName!.isNotEmpty) 'liaisonName': liaisonName,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (whatsapp != null && whatsapp!.isNotEmpty) 'whatsapp': whatsapp,
      if (jobTitle != null && jobTitle!.isNotEmpty) 'jobTitle': jobTitle,
      if (languageJurisdiction != null && languageJurisdiction!.isNotEmpty)
        'languageJurisdiction': languageJurisdiction,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (country != null && country!.isNotEmpty) 'country': country,
      if (offloadingSpecs.isNotEmpty) 'offloadingSpecs': normalizeOffloadingSpecs(offloadingSpecs),
      if (creditLimit != null) 'creditLimit': creditLimit,
      if (terms != null && terms!.isNotEmpty) 'terms': terms,
      if (leadTime != null && leadTime!.isNotEmpty) 'leadTime': leadTime,
      if (leadTimeDays != null) 'leadTimeDays': leadTimeDays,
      if (taxId != null && taxId!.isNotEmpty) 'taxId': taxId,
      if (vatNumber != null && vatNumber!.isNotEmpty) 'vatNumber': vatNumber,
      if (crNumber != null && crNumber!.isNotEmpty) 'crNumber': crNumber,
      if (currency != null && currency!.isNotEmpty) 'currency': currency,
      if (standards.isNotEmpty) 'standards': standards,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (balance != null) 'balance': balance,
      if (balanceStatus != null && balanceStatus!.isNotEmpty) 'balanceStatus': balanceStatus,
      if (verified != null) 'verified': verified,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  String toJsonString() => jsonEncode(toJson());
}
