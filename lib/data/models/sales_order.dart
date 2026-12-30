import 'dart:convert';
import 'package:json_annotation/json_annotation.dart';
import 'inventory_item.dart';

part 'sales_order.g.dart';

enum SalesOrderStatus { draft, preparation, review, painting, completed, cancelled }

double _parseDouble(dynamic val, [double def = 0.0]) {
  if (val == null) return def;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val) ?? def;
  return def;
}

double? _parseDoubleOrNull(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val);
  return null;
}

DateTime? _parseDateOrNull(dynamic val) {
  if (val == null) return null;
  if (val is DateTime) return val;
  if (val is String && val.isNotEmpty) return DateTime.tryParse(val);
  return null;
}

class OrderEditItemDiff {
  final String itemId;
  final String? itemCode;
  final String? itemName;
  final double? oldQty;
  final double? newQty;
  final double? quantity;

  const OrderEditItemDiff({
    required this.itemId,
    this.itemCode,
    this.itemName,
    this.oldQty,
    this.newQty,
    this.quantity,
  });

  factory OrderEditItemDiff.fromJson(Map<String, dynamic> json) {
    return OrderEditItemDiff(
      itemId: (json['item_id'] ?? json['itemId'] ?? json['id'] ?? '').toString(),
      itemCode: (json['item_code'] ?? json['itemCode'] ?? json['code']) as String?,
      itemName: (json['item_name'] ?? json['itemName'] ?? json['name']) as String?,
      oldQty: _parseDoubleOrNull(json['old_qty'] ?? json['oldQty'] ?? json['fromQty'] ?? json['from']),
      newQty: _parseDoubleOrNull(json['new_qty'] ?? json['newQty'] ?? json['toQty'] ?? json['to']),
      quantity: _parseDoubleOrNull(json['quantity'] ?? json['qty']),
    );
  }

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        if (itemCode != null) 'itemCode': itemCode,
        if (itemName != null) 'itemName': itemName,
        if (oldQty != null) 'oldQty': oldQty,
        if (newQty != null) 'newQty': newQty,
        if (quantity != null) 'quantity': quantity,
      };
}

class OrderEditSummary {
  final List<OrderEditItemDiff> added;
  final List<OrderEditItemDiff> removed;
  final List<OrderEditItemDiff> quantityChanged;
  final List<String> changedFields;

  const OrderEditSummary({
    this.added = const [],
    this.removed = const [],
    this.quantityChanged = const [],
    this.changedFields = const [],
  });

  bool get isEmpty =>
      added.isEmpty &&
      removed.isEmpty &&
      quantityChanged.isEmpty &&
      changedFields.isEmpty;

  factory OrderEditSummary.fromJson(Map<String, dynamic> json) {
    List<OrderEditItemDiff> parseDiffList(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(OrderEditItemDiff.fromJson)
          .toList();
    }

    final rawFields = json['changedFields'] ?? json['changed_fields'];
    final fields = rawFields is List
        ? rawFields.map((e) => e.toString()).toList()
        : const <String>[];

    return OrderEditSummary(
      added: parseDiffList(json['added']),
      removed: parseDiffList(json['removed']),
      quantityChanged: parseDiffList(json['quantityChanged'] ?? json['quantity_changed']),
      changedFields: fields,
    );
  }

  static OrderEditSummary? tryParse(dynamic raw) {
    if (raw == null) return null;
    if (raw is OrderEditSummary) return raw;
    if (raw is Map<String, dynamic>) return OrderEditSummary.fromJson(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return OrderEditSummary.fromJson(decoded);
        }
      } catch (_) {}
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'added': added.map((e) => e.toJson()).toList(),
        'removed': removed.map((e) => e.toJson()).toList(),
        'quantityChanged': quantityChanged.map((e) => e.toJson()).toList(),
        'changedFields': changedFields,
      };
}

class SalesOrderReference {
  final String id;
  final String orderNumber;
  final String? status;
  final String? customerName;
  final DateTime? createdAt;

  const SalesOrderReference({
    required this.id,
    required this.orderNumber,
    this.status,
    this.customerName,
    this.createdAt,
  });

  factory SalesOrderReference.fromJson(Map<String, dynamic> json) {
    return SalesOrderReference(
      id: (json['id'] ?? '').toString(),
      orderNumber: (json['order_number'] ?? json['orderNumber'] ?? '').toString(),
      status: json['status']?.toString(),
      customerName: (json['customer_name'] ?? json['customerName']) as String?,
      createdAt: _parseDateOrNull(json['created_at'] ?? json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_number': orderNumber,
        if (status != null) 'status': status,
        if (customerName != null) 'customer_name': customerName,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      };
}

class SalesOrderGroupWeight {
  final String groupKey;
  final String? groupId;
  final String? groupName;
  final double actualWeight;

  const SalesOrderGroupWeight({
    required this.groupKey,
    this.groupId,
    this.groupName,
    required this.actualWeight,
  });

  factory SalesOrderGroupWeight.fromJson(Map<String, dynamic> json) {
    return SalesOrderGroupWeight(
      groupKey: (json['group_key'] ?? json['groupKey'] ?? '').toString(),
      groupId: (json['group_id'] ?? json['groupId'])?.toString(),
      groupName: (json['group_name'] ?? json['groupName']) as String?,
      actualWeight: _parseDouble(json['actual_weight'] ?? json['actualWeight']),
    );
  }

  Map<String, dynamic> toJson() => {
        'groupKey': groupKey,
        if (groupId != null) 'groupId': groupId,
        if (groupName != null) 'groupName': groupName,
        'actualWeight': actualWeight,
      };
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SalesOrderItem {
  final String id;
  final InventoryItem item;
  final double quantity; // usually pieces
  final double height;
  final double? actualWeight;
  final double? unitWeight;
  final String? notes;
  final String? bayLocation;
  final bool isVerified;

  @JsonKey(name: 'group_id')
  final String? groupId;
  @JsonKey(name: 'group_name')
  final String? groupName;
  @JsonKey(name: 'requested_quantity')
  final double? requestedQuantity;
  @JsonKey(name: 'item_total_qty')
  final double? itemTotalQty;
  @JsonKey(name: 'item_reserved_quantity')
  final double? itemReservedQuantity;
  @JsonKey(name: 'item_available_qty')
  final double? itemAvailableQty;
  @JsonKey(name: 'prepared_checked', defaultValue: false)
  final bool preparedChecked;
  @JsonKey(name: 'reviewed_checked', defaultValue: false)
  final bool reviewedChecked;

  const SalesOrderItem({
    required this.id,
    required this.item,
    required this.quantity,
    required this.height,
    this.actualWeight,
    this.unitWeight,
    this.notes,
    this.bayLocation,
    this.isVerified = false,
    this.groupId,
    this.groupName,
    this.requestedQuantity,
    this.itemTotalQty,
    this.itemReservedQuantity,
    this.itemAvailableQty,
    this.preparedChecked = false,
    this.reviewedChecked = false,
  });

  factory SalesOrderItem.fromJson(Map<String, dynamic> json) {
    final itemMap = json['item'] is Map<String, dynamic>
        ? json['item'] as Map<String, dynamic>
        : <String, dynamic>{
            'id': json['item_id'] ?? json['itemId'] ?? '',
            'code': json['item_code'] ?? json['code'] ?? '',
            'number': json['item_number'] ?? json['number'] ?? '',
            'nameEn': json['item_name_en'] ?? json['nameEn'] ?? 'Profile',
            'nameAr': json['item_name_ar'] ?? json['nameAr'] ?? '',
            'nameHe': json['item_name_he'] ?? json['nameHe'] ?? '',
            'system': json['system_name'] ?? json['system'] ?? '',
            'location': json['location_name'] ?? json['location'] ?? 'Bay B-04',
            'color': json['color_name'] ?? json['color'] ?? '',
            'group': json['group_name'] ?? json['groupName'] ?? json['group'] ?? '',
            'height': _parseDouble(json['height'], 6.0),
            'quantity': _parseDouble(json['item_total_qty'] ?? json['quantity'], 10.0),
            'reservedQuantity': _parseDouble(json['item_reserved_quantity'], 0.0),
            'imagePath': json['item_image_path'] ?? json['imagePath'],
          };

    final rawGroupId = json['group_id'] ?? json['groupId'];
    final rawGroupName = json['group_name'] ?? json['groupName'];

    return SalesOrderItem(
      id: (json['id'] ?? json['itemId'] ?? '').toString(),
      item: InventoryItem.fromJson(itemMap),
      quantity: _parseDouble(json['quantity']),
      height: _parseDouble(json['height']),
      actualWeight: _parseDoubleOrNull(json['actual_weight'] ?? json['actualWeight']),
      unitWeight: _parseDoubleOrNull(json['unit_weight'] ?? json['unitWeight']),
      notes: json['notes'] as String?,
      bayLocation: (json['bay_location'] ?? json['bayLocation'] ?? json['location']) as String?,
      isVerified: json['is_verified'] == true || json['isVerified'] == true,
      groupId: rawGroupId != null && rawGroupId.toString().isNotEmpty ? rawGroupId.toString() : null,
      groupName: rawGroupName != null && rawGroupName.toString().trim().isNotEmpty
          ? rawGroupName.toString().trim()
          : null,
      requestedQuantity: _parseDoubleOrNull(json['requested_quantity'] ?? json['requestedQuantity']),
      itemTotalQty: _parseDoubleOrNull(json['item_total_qty'] ?? json['itemTotalQty']),
      itemReservedQuantity: _parseDoubleOrNull(json['item_reserved_quantity'] ?? json['itemReservedQuantity']),
      itemAvailableQty: _parseDoubleOrNull(json['item_available_qty'] ?? json['itemAvailableQty']),
      preparedChecked: json['prepared_checked'] == true || json['preparedChecked'] == true,
      reviewedChecked: json['reviewed_checked'] == true || json['reviewedChecked'] == true,
    );
  }

  Map<String, dynamic> toJson() => _$SalesOrderItemToJson(this);

  SalesOrderItem copyWith({
    String? id,
    InventoryItem? item,
    double? quantity,
    double? height,
    double? actualWeight,
    double? unitWeight,
    String? notes,
    String? bayLocation,
    bool? isVerified,
    String? groupId,
    String? groupName,
    double? requestedQuantity,
    double? itemTotalQty,
    double? itemReservedQuantity,
    double? itemAvailableQty,
    bool? preparedChecked,
    bool? reviewedChecked,
  }) {
    return SalesOrderItem(
      id: id ?? this.id,
      item: item ?? this.item,
      quantity: quantity ?? this.quantity,
      height: height ?? this.height,
      actualWeight: actualWeight ?? this.actualWeight,
      unitWeight: unitWeight ?? this.unitWeight,
      notes: notes ?? this.notes,
      bayLocation: bayLocation ?? this.bayLocation,
      isVerified: isVerified ?? this.isVerified,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      requestedQuantity: requestedQuantity ?? this.requestedQuantity,
      itemTotalQty: itemTotalQty ?? this.itemTotalQty,
      itemReservedQuantity: itemReservedQuantity ?? this.itemReservedQuantity,
      itemAvailableQty: itemAvailableQty ?? this.itemAvailableQty,
      preparedChecked: preparedChecked ?? this.preparedChecked,
      reviewedChecked: reviewedChecked ?? this.reviewedChecked,
    );
  }

  /// Effective group name falling back to InventoryItem.group
  String? get effectiveGroupName {
    if (groupName != null && groupName!.trim().isNotEmpty) return groupName!.trim();
    if (item.group.trim().isNotEmpty) return item.group.trim();
    return null;
  }

  /// Theoretical CAD mass = unitWeight * quantity or (metricDensity * height * quantity)
  double get estimatedWeight {
    if (unitWeight != null && unitWeight! > 0) {
      return unitWeight! * quantity;
    }
    final effectiveHeight = height > 0 ? height : (item.height > 0 ? item.height : 6.0);
    return quantity * effectiveHeight * 1.5;
  }

  /// Alias for estimatedWeight
  double get theoreticalWeight => estimatedWeight;

  /// Convenience display accessors
  String? get itemCode => item.code.isNotEmpty ? item.code : null;
  String? get itemName => item.nameEn.isNotEmpty ? item.nameEn : (item.nameAr.isNotEmpty ? item.nameAr : null);

  /// Percentage variance: ((Actual - Theoretical) / Theoretical) * 100
  double get calculatedVariance {
    if (actualWeight == null || estimatedWeight <= 0) return 0.0;
    return ((actualWeight! - estimatedWeight) / estimatedWeight) * 100.0;
  }

  /// True if within +/- 3.0% tolerance limit
  bool get isWithinTolerance {
    if (actualWeight == null) return true;
    return calculatedVariance.abs() <= 3.0;
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SalesOrderTimelineEvent {
  final String status;
  final String user;
  final DateTime date;
  final String? details;

  const SalesOrderTimelineEvent({
    required this.status,
    required this.user,
    required this.date,
    this.details,
  });

  factory SalesOrderTimelineEvent.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic d) {
      if (d is DateTime) return d;
      if (d is String) return DateTime.tryParse(d) ?? DateTime.now();
      return DateTime.now();
    }

    return SalesOrderTimelineEvent(
      status: (json['status'] ?? 'Updated').toString(),
      user: (json['changed_by_name'] ?? json['user'] ?? 'System').toString(),
      date: parseDate(json['created_at'] ?? json['date']),
      details: json['details'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$SalesOrderTimelineEventToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class SalesOrder {
  final String id;
  final String orderNumber;
  final String customerId;
  final String? customerName;
  final String? customerLocation;
  final SalesOrderStatus status;

  @JsonKey(name: 'preparer_id')
  final String? preparerId;
  final String? preparerName;
  final String? reviewerName;

  final String? notes;

  @JsonKey(defaultValue: false)
  final bool isPainting;

  @JsonKey(name: 'sent_to_painting_at')
  final DateTime? sentToPaintingAt;

  @JsonKey(name: 'color_name')
  final String? color;
  final String? colorId;
  final String? colorHex;

  @JsonKey(name: 'created_at')
  final DateTime date;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @JsonKey(name: 'reference_order_id')
  final String? referenceOrderId;

  @JsonKey(name: 'reference_order_number')
  final String? referenceOrderNumber;

  @JsonKey(name: 'referenced_by', defaultValue: [])
  final List<SalesOrderReference> referencedBy;

  @JsonKey(name: 'last_edited_at')
  final DateTime? lastEditedAt;

  @JsonKey(name: 'last_edited_by')
  final String? lastEditedBy;

  @JsonKey(name: 'last_editor_name')
  final String? lastEditorName;

  @JsonKey(name: 'last_edited_in_status')
  final String? lastEditedInStatus;

  @JsonKey(name: 'last_edit_summary')
  final OrderEditSummary? lastEditSummary;

  @JsonKey(name: 'update_banner_dismissed', defaultValue: false)
  final bool updateBannerDismissed;

  @JsonKey(name: 'has_unread_update', defaultValue: false)
  final bool hasUnreadUpdate;

  @JsonKey(name: 'group_weights', defaultValue: [])
  final List<SalesOrderGroupWeight> groupWeights;

  final String? poNumber;
  final String? deliveryBay;
  final DateTime? targetDispatchDate;
  final bool isRush;

  final double? actualScaleMass;
  final double? theoreticalCadMass;
  final String? scaleUnitId;

  @JsonKey(defaultValue: [])
  final List<SalesOrderItem> items;

  @JsonKey(name: 'status_history', defaultValue: [])
  final List<SalesOrderTimelineEvent> statusHistory;

  const SalesOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    this.customerName,
    this.customerLocation,
    required this.status,
    this.preparerId,
    this.preparerName,
    this.reviewerName,
    this.notes,
    required this.isPainting,
    this.sentToPaintingAt,
    this.color,
    this.colorId,
    this.colorHex,
    required this.date,
    this.updatedAt,
    this.referenceOrderId,
    this.referenceOrderNumber,
    this.referencedBy = const [],
    this.lastEditedAt,
    this.lastEditedBy,
    this.lastEditorName,
    this.lastEditedInStatus,
    this.lastEditSummary,
    this.updateBannerDismissed = false,
    this.hasUnreadUpdate = false,
    this.groupWeights = const [],
    this.poNumber,
    this.deliveryBay,
    this.targetDispatchDate,
    this.isRush = false,
    this.actualScaleMass,
    this.theoreticalCadMass,
    this.scaleUnitId,
    required this.items,
    required this.statusHistory,
  });

  factory SalesOrder.fromJson(Map<String, dynamic> json) {
    SalesOrderStatus parseStatus(dynamic s) {
      if (s is SalesOrderStatus) return s;
      final str = s?.toString().toLowerCase().trim() ?? 'draft';
      switch (str) {
        case 'preparation':
        case 'prep':
        case 'in production':
        case 'production':
          return SalesOrderStatus.preparation;
        case 'review':
        case 'qa review':
          return SalesOrderStatus.review;
        case 'painting':
        case 'coating':
          return SalesOrderStatus.painting;
        case 'completed':
        case 'dispatched':
          return SalesOrderStatus.completed;
        case 'cancelled':
          return SalesOrderStatus.cancelled;
        default:
          return SalesOrderStatus.draft;
      }
    }

    DateTime parseDate(dynamic d) {
      if (d is DateTime) return d;
      if (d is String) return DateTime.tryParse(d) ?? DateTime.now();
      return DateTime.now();
    }

    final rawItems = (json['items'] as List<dynamic>?) ?? [];
    final rawHistory = (json['status_history'] ?? json['history']) as List<dynamic>? ?? [];
    final rawReferencedBy = (json['referenced_by'] ?? json['referencedBy']) as List<dynamic>? ?? [];
    final rawGroupWeights = (json['group_weights'] ?? json['groupWeights']) as List<dynamic>? ?? [];

    return SalesOrder(
      id: (json['id'] ?? '').toString(),
      orderNumber: (json['order_number'] ?? json['orderNumber'] ?? '').toString(),
      customerId: (json['customer_id'] ?? json['customerId'] ?? '').toString(),
      customerName: (json['customer_name'] ?? json['customerName'] ?? json['customer']) as String?,
      customerLocation: (json['customer_location'] ?? json['customerLocation'] ?? json['location']) as String?,
      status: parseStatus(json['status']),
      preparerId: (json['preparer_id'] ?? json['preparerId']) as String?,
      preparerName: (json['preparer_name'] ?? json['preparerName']) as String?,
      reviewerName: (json['reviewer_name'] ?? json['reviewerName']) as String?,
      notes: json['notes'] as String?,
      isPainting: json['is_painting'] == true || json['isPainting'] == true,
      sentToPaintingAt: _parseDateOrNull(json['sent_to_painting_at'] ?? json['sentToPaintingAt']),
      color: (json['color_name'] ?? json['color']) as String?,
      colorId: (json['color_id'] ?? json['colorId']) as String?,
      colorHex: (json['color_hex'] ?? json['colorHex']) as String?,
      date: parseDate(json['created_at'] ?? json['date']),
      updatedAt: _parseDateOrNull(json['updated_at'] ?? json['updatedAt']),
      referenceOrderId: (json['reference_order_id'] ?? json['referenceOrderId'])?.toString(),
      referenceOrderNumber: (json['reference_order_number'] ?? json['referenceOrderNumber']) as String?,
      referencedBy: rawReferencedBy
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderReference.fromJson)
          .toList(),
      lastEditedAt: _parseDateOrNull(json['last_edited_at'] ?? json['lastEditedAt']),
      lastEditedBy: (json['last_edited_by'] ?? json['lastEditedBy'])?.toString(),
      lastEditorName: (json['last_editor_name'] ?? json['lastEditorName']) as String?,
      lastEditedInStatus: (json['last_edited_in_status'] ?? json['lastEditedInStatus']) as String?,
      lastEditSummary: OrderEditSummary.tryParse(json['last_edit_summary'] ?? json['lastEditSummary']),
      updateBannerDismissed:
          json['update_banner_dismissed'] == true || json['updateBannerDismissed'] == true,
      hasUnreadUpdate: json['has_unread_update'] == true || json['hasUnreadUpdate'] == true,
      groupWeights: rawGroupWeights
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderGroupWeight.fromJson)
          .toList(),
      poNumber: (json['po_number'] ?? json['poNumber'] ?? json['customer_po']) as String?,
      deliveryBay: (json['delivery_bay'] ?? json['deliveryBay'] ?? json['bay']) as String?,
      targetDispatchDate: json['target_dispatch_date'] != null
          ? parseDate(json['target_dispatch_date'])
          : null,
      isRush: json['is_rush'] == true || json['isRush'] == true,
      actualScaleMass: _parseDoubleOrNull(json['actual_scale_mass'] ?? json['actualScaleMass']),
      theoreticalCadMass: _parseDoubleOrNull(json['theoretical_cad_mass'] ?? json['theoreticalCadMass']),
      scaleUnitId: (json['scale_unit_id'] ?? json['scaleUnitId']) as String?,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderItem.fromJson)
          .toList(),
      statusHistory: rawHistory
          .whereType<Map<String, dynamic>>()
          .map(SalesOrderTimelineEvent.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => _$SalesOrderToJson(this);

  SalesOrder copyWith({
    String? id,
    String? orderNumber,
    String? customerId,
    String? customerName,
    String? customerLocation,
    SalesOrderStatus? status,
    String? preparerId,
    String? preparerName,
    String? reviewerName,
    String? notes,
    bool? isPainting,
    DateTime? sentToPaintingAt,
    String? color,
    String? colorId,
    String? colorHex,
    DateTime? date,
    DateTime? updatedAt,
    String? referenceOrderId,
    String? referenceOrderNumber,
    List<SalesOrderReference>? referencedBy,
    DateTime? lastEditedAt,
    String? lastEditedBy,
    String? lastEditorName,
    String? lastEditedInStatus,
    OrderEditSummary? lastEditSummary,
    bool? updateBannerDismissed,
    bool? hasUnreadUpdate,
    List<SalesOrderGroupWeight>? groupWeights,
    String? poNumber,
    String? deliveryBay,
    DateTime? targetDispatchDate,
    bool? isRush,
    double? actualScaleMass,
    double? theoreticalCadMass,
    String? scaleUnitId,
    List<SalesOrderItem>? items,
    List<SalesOrderTimelineEvent>? statusHistory,
  }) {
    return SalesOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerLocation: customerLocation ?? this.customerLocation,
      status: status ?? this.status,
      preparerId: preparerId ?? this.preparerId,
      preparerName: preparerName ?? this.preparerName,
      reviewerName: reviewerName ?? this.reviewerName,
      notes: notes ?? this.notes,
      isPainting: isPainting ?? this.isPainting,
      sentToPaintingAt: sentToPaintingAt ?? this.sentToPaintingAt,
      color: color ?? this.color,
      colorId: colorId ?? this.colorId,
      colorHex: colorHex ?? this.colorHex,
      date: date ?? this.date,
      updatedAt: updatedAt ?? this.updatedAt,
      referenceOrderId: referenceOrderId ?? this.referenceOrderId,
      referenceOrderNumber: referenceOrderNumber ?? this.referenceOrderNumber,
      referencedBy: referencedBy ?? this.referencedBy,
      lastEditedAt: lastEditedAt ?? this.lastEditedAt,
      lastEditedBy: lastEditedBy ?? this.lastEditedBy,
      lastEditorName: lastEditorName ?? this.lastEditorName,
      lastEditedInStatus: lastEditedInStatus ?? this.lastEditedInStatus,
      lastEditSummary: lastEditSummary ?? this.lastEditSummary,
      updateBannerDismissed: updateBannerDismissed ?? this.updateBannerDismissed,
      hasUnreadUpdate: hasUnreadUpdate ?? this.hasUnreadUpdate,
      groupWeights: groupWeights ?? this.groupWeights,
      poNumber: poNumber ?? this.poNumber,
      deliveryBay: deliveryBay ?? this.deliveryBay,
      targetDispatchDate: targetDispatchDate ?? this.targetDispatchDate,
      isRush: isRush ?? this.isRush,
      actualScaleMass: actualScaleMass ?? this.actualScaleMass,
      theoreticalCadMass: theoreticalCadMass ?? this.theoreticalCadMass,
      scaleUnitId: scaleUnitId ?? this.scaleUnitId,
      items: items ?? this.items,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  double get totalEstimatedWeight {
    if (theoreticalCadMass != null && theoreticalCadMass! > 0) {
      return theoreticalCadMass!;
    }
    return items.fold(0.0, (sum, item) => sum + item.estimatedWeight);
  }

  double get totalActualWeight {
    if (actualScaleMass != null && actualScaleMass! > 0) {
      return actualScaleMass!;
    }
    if (groupWeights.isNotEmpty) {
      return groupWeights.fold(0.0, (sum, gw) => sum + gw.actualWeight);
    }
    return items.fold(0.0, (sum, item) => sum + (item.actualWeight ?? item.estimatedWeight));
  }

  double get totalVariance {
    if (totalEstimatedWeight <= 0) return 0.0;
    return ((totalActualWeight - totalEstimatedWeight) / totalEstimatedWeight) * 100.0;
  }

  bool get isWithinOverallTolerance {
    return totalVariance.abs() <= 3.0;
  }
}
