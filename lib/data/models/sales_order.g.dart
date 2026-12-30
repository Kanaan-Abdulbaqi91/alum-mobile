// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SalesOrderItem _$SalesOrderItemFromJson(Map<String, dynamic> json) =>
    SalesOrderItem(
      id: json['id'] as String,
      item: InventoryItem.fromJson(json['item'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      actualWeight: (json['actual_weight'] as num?)?.toDouble(),
      unitWeight: (json['unit_weight'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      bayLocation: json['bay_location'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      groupId: json['group_id'] as String?,
      groupName: json['group_name'] as String?,
      requestedQuantity: (json['requested_quantity'] as num?)?.toDouble(),
      itemTotalQty: (json['item_total_qty'] as num?)?.toDouble(),
      itemReservedQuantity: (json['item_reserved_quantity'] as num?)
          ?.toDouble(),
      itemAvailableQty: (json['item_available_qty'] as num?)?.toDouble(),
      preparedChecked: json['prepared_checked'] as bool? ?? false,
      reviewedChecked: json['reviewed_checked'] as bool? ?? false,
    );

Map<String, dynamic> _$SalesOrderItemToJson(SalesOrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'item': instance.item,
      'quantity': instance.quantity,
      'height': instance.height,
      'actual_weight': instance.actualWeight,
      'unit_weight': instance.unitWeight,
      'notes': instance.notes,
      'bay_location': instance.bayLocation,
      'is_verified': instance.isVerified,
      'group_id': instance.groupId,
      'group_name': instance.groupName,
      'requested_quantity': instance.requestedQuantity,
      'item_total_qty': instance.itemTotalQty,
      'item_reserved_quantity': instance.itemReservedQuantity,
      'item_available_qty': instance.itemAvailableQty,
      'prepared_checked': instance.preparedChecked,
      'reviewed_checked': instance.reviewedChecked,
    };

SalesOrderTimelineEvent _$SalesOrderTimelineEventFromJson(
  Map<String, dynamic> json,
) => SalesOrderTimelineEvent(
  status: json['status'] as String,
  user: json['user'] as String,
  date: DateTime.parse(json['date'] as String),
  details: json['details'] as String?,
);

Map<String, dynamic> _$SalesOrderTimelineEventToJson(
  SalesOrderTimelineEvent instance,
) => <String, dynamic>{
  'status': instance.status,
  'user': instance.user,
  'date': instance.date.toIso8601String(),
  'details': instance.details,
};

SalesOrder _$SalesOrderFromJson(Map<String, dynamic> json) => SalesOrder(
  id: json['id'] as String,
  orderNumber: json['order_number'] as String,
  customerId: json['customer_id'] as String,
  customerName: json['customer_name'] as String?,
  customerLocation: json['customer_location'] as String?,
  status: $enumDecode(_$SalesOrderStatusEnumMap, json['status']),
  preparerId: json['preparer_id'] as String?,
  preparerName: json['preparer_name'] as String?,
  reviewerName: json['reviewer_name'] as String?,
  notes: json['notes'] as String?,
  isPainting: json['is_painting'] as bool? ?? false,
  sentToPaintingAt: json['sent_to_painting_at'] == null
      ? null
      : DateTime.parse(json['sent_to_painting_at'] as String),
  color: json['color_name'] as String?,
  colorId: json['color_id'] as String?,
  colorHex: json['color_hex'] as String?,
  date: DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  referenceOrderId: json['reference_order_id'] as String?,
  referenceOrderNumber: json['reference_order_number'] as String?,
  referencedBy:
      (json['referenced_by'] as List<dynamic>?)
          ?.map((e) => SalesOrderReference.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  lastEditedAt: json['last_edited_at'] == null
      ? null
      : DateTime.parse(json['last_edited_at'] as String),
  lastEditedBy: json['last_edited_by'] as String?,
  lastEditorName: json['last_editor_name'] as String?,
  lastEditedInStatus: json['last_edited_in_status'] as String?,
  lastEditSummary: json['last_edit_summary'] == null
      ? null
      : OrderEditSummary.fromJson(
          json['last_edit_summary'] as Map<String, dynamic>,
        ),
  updateBannerDismissed: json['update_banner_dismissed'] as bool? ?? false,
  hasUnreadUpdate: json['has_unread_update'] as bool? ?? false,
  groupWeights:
      (json['group_weights'] as List<dynamic>?)
          ?.map(
            (e) => SalesOrderGroupWeight.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
  poNumber: json['po_number'] as String?,
  deliveryBay: json['delivery_bay'] as String?,
  targetDispatchDate: json['target_dispatch_date'] == null
      ? null
      : DateTime.parse(json['target_dispatch_date'] as String),
  isRush: json['is_rush'] as bool? ?? false,
  actualScaleMass: (json['actual_scale_mass'] as num?)?.toDouble(),
  theoreticalCadMass: (json['theoretical_cad_mass'] as num?)?.toDouble(),
  scaleUnitId: json['scale_unit_id'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SalesOrderItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  statusHistory:
      (json['status_history'] as List<dynamic>?)
          ?.map(
            (e) => SalesOrderTimelineEvent.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
);

Map<String, dynamic> _$SalesOrderToJson(SalesOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_number': instance.orderNumber,
      'customer_id': instance.customerId,
      'customer_name': instance.customerName,
      'customer_location': instance.customerLocation,
      'status': _$SalesOrderStatusEnumMap[instance.status]!,
      'preparer_id': instance.preparerId,
      'preparer_name': instance.preparerName,
      'reviewer_name': instance.reviewerName,
      'notes': instance.notes,
      'is_painting': instance.isPainting,
      'sent_to_painting_at': instance.sentToPaintingAt?.toIso8601String(),
      'color_name': instance.color,
      'color_id': instance.colorId,
      'color_hex': instance.colorHex,
      'created_at': instance.date.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'reference_order_id': instance.referenceOrderId,
      'reference_order_number': instance.referenceOrderNumber,
      'referenced_by': instance.referencedBy,
      'last_edited_at': instance.lastEditedAt?.toIso8601String(),
      'last_edited_by': instance.lastEditedBy,
      'last_editor_name': instance.lastEditorName,
      'last_edited_in_status': instance.lastEditedInStatus,
      'last_edit_summary': instance.lastEditSummary,
      'update_banner_dismissed': instance.updateBannerDismissed,
      'has_unread_update': instance.hasUnreadUpdate,
      'group_weights': instance.groupWeights,
      'po_number': instance.poNumber,
      'delivery_bay': instance.deliveryBay,
      'target_dispatch_date': instance.targetDispatchDate?.toIso8601String(),
      'is_rush': instance.isRush,
      'actual_scale_mass': instance.actualScaleMass,
      'theoretical_cad_mass': instance.theoreticalCadMass,
      'scale_unit_id': instance.scaleUnitId,
      'items': instance.items,
      'status_history': instance.statusHistory,
    };

const _$SalesOrderStatusEnumMap = {
  SalesOrderStatus.draft: 'draft',
  SalesOrderStatus.preparation: 'preparation',
  SalesOrderStatus.review: 'review',
  SalesOrderStatus.painting: 'painting',
  SalesOrderStatus.completed: 'completed',
  SalesOrderStatus.cancelled: 'cancelled',
};
