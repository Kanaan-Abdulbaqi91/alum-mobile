/// Models for Inventory Quantity Adjustments (Audit + Manager Approval),
/// mirroring `backend/src/routes/items.ts` & `frontend/src/pages/StockAdjustmentsTab.tsx`.
library;

class StaleStockException implements Exception {
  final String message;
  final int currentQuantity;
  final int quantityBeforeRequest;

  const StaleStockException({
    required this.message,
    required this.currentQuantity,
    required this.quantityBeforeRequest,
  });

  @override
  String toString() => message;
}

const List<String> kAdjustmentReasonCategories = [
  'physical_count',
  'damaged_scrap',
  'return',
  'data_correction',
  'other',
];

String adjustmentReasonLabel(String category) {
  switch (category) {
    case 'physical_count':
      return 'Physical Count';
    case 'damaged_scrap':
      return 'Damaged / Scrap';
    case 'return':
      return 'Return';
    case 'data_correction':
      return 'Data Correction';
    case 'other':
    default:
      return 'Other';
  }
}

class QuantityAdjustmentItemSummary {
  final String id;
  final String? nameEn;
  final String? nameAr;
  final String? nameHe;
  final String? code;
  final int currentQuantity;
  final int? lowStockThreshold;

  const QuantityAdjustmentItemSummary({
    required this.id,
    this.nameEn,
    this.nameAr,
    this.nameHe,
    this.code,
    this.currentQuantity = 0,
    this.lowStockThreshold,
  });

  String localizedName(String languageCode) {
    if (languageCode == 'ar' && (nameAr?.isNotEmpty ?? false)) return nameAr!;
    if (languageCode == 'he' && (nameHe?.isNotEmpty ?? false)) return nameHe!;
    return nameEn ?? nameAr ?? nameHe ?? code ?? 'Item';
  }

  factory QuantityAdjustmentItemSummary.fromJson(Map<String, dynamic> json) {
    return QuantityAdjustmentItemSummary(
      id: json['id']?.toString() ?? '',
      nameEn: (json['nameEn'] ?? json['name_en'])?.toString(),
      nameAr: (json['nameAr'] ?? json['name_ar'])?.toString(),
      nameHe: (json['nameHe'] ?? json['name_he'])?.toString(),
      code: json['code']?.toString(),
      currentQuantity: (json['currentQuantity'] ?? json['current_quantity'] as num?)?.toInt() ?? 0,
      lowStockThreshold: (json['lowStockThreshold'] ?? json['low_stock_threshold']) != null
          ? ((json['lowStockThreshold'] ?? json['low_stock_threshold']) as num).toInt()
          : null,
    );
  }
}

class QuantityAdjustmentRecord {
  final String id;
  final String itemId;
  final QuantityAdjustmentItemSummary? item;
  final String adjustmentType; // 'delta' | 'set_exact'
  final int quantityBeforeRequest;
  final int delta;
  final int requestedQuantity;
  final int? quantityBeforeApproval;
  final int? quantityAfterApproval;
  final String reasonCategory;
  final String notes;
  final String status; // 'pending' | 'approved' | 'rejected' | 'cancelled'
  final String requestedBy;
  final String requestedByName;
  final String? reviewedBy;
  final String? reviewedByName;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final bool isStale;

  const QuantityAdjustmentRecord({
    required this.id,
    required this.itemId,
    this.item,
    required this.adjustmentType,
    required this.quantityBeforeRequest,
    required this.delta,
    required this.requestedQuantity,
    this.quantityBeforeApproval,
    this.quantityAfterApproval,
    required this.reasonCategory,
    required this.notes,
    required this.status,
    required this.requestedBy,
    required this.requestedByName,
    this.reviewedBy,
    this.reviewedByName,
    this.rejectionReason,
    required this.createdAt,
    this.reviewedAt,
    this.isStale = false,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  String get signedDelta => delta > 0 ? '+$delta' : '$delta';

  factory QuantityAdjustmentRecord.fromJson(Map<String, dynamic> json) {
    final itemMap = json['item'] is Map ? Map<String, dynamic>.from(json['item'] as Map) : null;
    final createdRaw = (json['createdAt'] ?? json['created_at'])?.toString();
    final reviewedRaw = (json['reviewedAt'] ?? json['reviewed_at'])?.toString();
    return QuantityAdjustmentRecord(
      id: json['id']?.toString() ?? '',
      itemId: (json['itemId'] ?? json['item_id'])?.toString() ?? '',
      item: itemMap != null ? QuantityAdjustmentItemSummary.fromJson(itemMap) : null,
      adjustmentType: (json['adjustmentType'] ?? json['adjustment_type'])?.toString() ?? 'delta',
      quantityBeforeRequest:
          ((json['quantityBeforeRequest'] ?? json['quantity_before_request']) as num?)?.toInt() ?? 0,
      delta: (json['delta'] as num?)?.toInt() ?? 0,
      requestedQuantity:
          ((json['requestedQuantity'] ?? json['requested_quantity']) as num?)?.toInt() ?? 0,
      quantityBeforeApproval:
          ((json['quantityBeforeApproval'] ?? json['quantity_before_approval']) as num?)?.toInt(),
      quantityAfterApproval:
          ((json['quantityAfterApproval'] ?? json['quantity_after_approval']) as num?)?.toInt(),
      reasonCategory: (json['reasonCategory'] ?? json['reason_category'])?.toString() ?? 'other',
      notes: json['notes']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      requestedBy: (json['requestedBy'] ?? json['requested_by'])?.toString() ?? '',
      requestedByName:
          (json['requestedByName'] ?? json['requested_by_name'])?.toString() ?? 'Staff',
      reviewedBy: (json['reviewedBy'] ?? json['reviewed_by'])?.toString(),
      reviewedByName: (json['reviewedByName'] ?? json['reviewed_by_name'])?.toString(),
      rejectionReason: (json['rejectionReason'] ?? json['rejection_reason'])?.toString(),
      createdAt: createdRaw != null ? (DateTime.tryParse(createdRaw) ?? DateTime.now()) : DateTime.now(),
      reviewedAt: reviewedRaw != null ? DateTime.tryParse(reviewedRaw) : null,
      isStale: json['isStale'] == true,
    );
  }
}

class QuantityAdjustmentsResponse {
  final List<QuantityAdjustmentRecord> adjustments;
  final int pendingCount;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const QuantityAdjustmentsResponse({
    required this.adjustments,
    required this.pendingCount,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory QuantityAdjustmentsResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['adjustments'] is List ? json['adjustments'] as List : const [];
    final pagination = json['pagination'] is Map
        ? Map<String, dynamic>.from(json['pagination'] as Map)
        : const <String, dynamic>{};
    return QuantityAdjustmentsResponse(
      adjustments: rawList
          .whereType<Map>()
          .map((e) => QuantityAdjustmentRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      pendingCount: (json['pendingCount'] as num?)?.toInt() ?? 0,
      page: (pagination['page'] as num?)?.toInt() ?? 1,
      limit: (pagination['limit'] as num?)?.toInt() ?? 20,
      total: (pagination['total'] as num?)?.toInt() ?? rawList.length,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
    );
  }
}
