// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseOrderItem _$PurchaseOrderItemFromJson(Map<String, dynamic> json) =>
    PurchaseOrderItem(
      id: json['id'] as String,
      item: InventoryItem.fromJson(json['item'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toDouble(),
      weightPerUnit: (json['weight_per_unit'] as num).toDouble(),
      receivedQuantity: (json['received_quantity'] as num?)?.toDouble(),
      cutLength: (json['cut_length'] as num?)?.toDouble(),
      bayLocation: json['bay_location'] as String?,
      pendingQuantity: (json['pending_quantity'] as num?)?.toDouble(),
      packagingType: json['packaging_type'] as String?,
      unit: json['unit'] as String? ?? 'pcs',
      calloutNote: json['callout_note'] as String?,
      directiveNote: json['directive_note'] as String?,
      profileType: json['profile_type'] as String?,
      weightPerMeter: (json['weight_per_meter'] as num?)?.toDouble(),
      code: json['code'] as String?,
      imagePath: json['image_path'] as String?,
      locationName: json['location_name'] as String?,
      availableQty: (json['available_qty'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PurchaseOrderItemToJson(PurchaseOrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'item': instance.item,
      'quantity': instance.quantity,
      'weight_per_unit': instance.weightPerUnit,
      'received_quantity': instance.receivedQuantity,
      'cut_length': instance.cutLength,
      'bay_location': instance.bayLocation,
      'pending_quantity': instance.pendingQuantity,
      'packaging_type': instance.packagingType,
      'unit': instance.unit,
      'callout_note': instance.calloutNote,
      'directive_note': instance.directiveNote,
      'profile_type': instance.profileType,
      'weight_per_meter': instance.weightPerMeter,
      'code': instance.code,
      'image_path': instance.imagePath,
      'location_name': instance.locationName,
      'available_qty': instance.availableQty,
    };

PurchaseOrderTimelineEvent _$PurchaseOrderTimelineEventFromJson(
  Map<String, dynamic> json,
) => PurchaseOrderTimelineEvent(
  status: json['status'] as String,
  user: json['user'] as String,
  date: DateTime.parse(json['date'] as String),
);

Map<String, dynamic> _$PurchaseOrderTimelineEventToJson(
  PurchaseOrderTimelineEvent instance,
) => <String, dynamic>{
  'status': instance.status,
  'user': instance.user,
  'date': instance.date.toIso8601String(),
};

DeliveryNoteItem _$DeliveryNoteItemFromJson(Map<String, dynamic> json) =>
    DeliveryNoteItem(
      id: json['id'] as String,
      itemNameEn: json['item_name_en'] as String?,
      itemNameAr: json['item_name_ar'] as String?,
      itemNameHe: json['item_name_he'] as String?,
      receivedQty: (json['received_qty'] as num).toDouble(),
    );

Map<String, dynamic> _$DeliveryNoteItemToJson(DeliveryNoteItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'item_name_en': instance.itemNameEn,
      'item_name_ar': instance.itemNameAr,
      'item_name_he': instance.itemNameHe,
      'received_qty': instance.receivedQty,
    };

DeliveryNote _$DeliveryNoteFromJson(Map<String, dynamic> json) => DeliveryNote(
  id: json['id'] as String,
  noteNumber: json['note_number'] as String,
  receivedByName: json['received_by_name'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => DeliveryNoteItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$DeliveryNoteToJson(DeliveryNote instance) =>
    <String, dynamic>{
      'id': instance.id,
      'note_number': instance.noteNumber,
      'received_by_name': instance.receivedByName,
      'created_at': instance.createdAt.toIso8601String(),
      'items': instance.items,
    };

PurchaseOrder _$PurchaseOrderFromJson(
  Map<String, dynamic> json,
) => PurchaseOrder(
  id: json['id'] as String,
  poNumber: json['po_number'] as String,
  supplierId: json['supplier_id'] as String,
  status: $enumDecode(_$PurchaseOrderStatusEnumMap, json['status']),
  responsibleUserId: json['responsible_user_id'] as String?,
  expectedArrivalDate: json['expected_arrival_date'] == null
      ? null
      : DateTime.parse(json['expected_arrival_date'] as String),
  notes: json['notes'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => PurchaseOrderItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  statusHistory:
      (json['status_history'] as List<dynamic>?)
          ?.map(
            (e) =>
                PurchaseOrderTimelineEvent.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      [],
  deliveryNotes:
      (json['delivery_notes'] as List<dynamic>?)
          ?.map((e) => DeliveryNote.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  supplierName: json['supplier_name'] as String?,
  supplierTier: json['supplier_tier'] as String?,
  dockBay: json['dock_bay'] as String?,
  plantLocation: json['plant_location'] as String?,
  logisticsCarrier: json['logistics_carrier'] as String?,
  waybillNumber: json['waybill_number'] as String?,
  isExpedited: json['is_expedited'] as bool? ?? false,
  responsibleUserName: json['responsible_user_name'] as String?,
  packagingDirectives: json['packaging_directives'] as String?,
  mtrFileName: json['mtr_file_name'] as String?,
  mtrFileSize: json['mtr_file_size'] as String?,
  customReceivedMass: (json['custom_received_mass'] as num?)?.toDouble(),
  customTotalMass: (json['custom_total_mass'] as num?)?.toDouble(),
  customReceivedPercentage: (json['custom_received_percentage'] as num?)
      ?.toDouble(),
);

Map<String, dynamic> _$PurchaseOrderToJson(PurchaseOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'po_number': instance.poNumber,
      'supplier_id': instance.supplierId,
      'status': _$PurchaseOrderStatusEnumMap[instance.status]!,
      'responsible_user_id': instance.responsibleUserId,
      'expected_arrival_date': instance.expectedArrivalDate?.toIso8601String(),
      'notes': instance.notes,
      'items': instance.items,
      'status_history': instance.statusHistory,
      'delivery_notes': instance.deliveryNotes,
      'supplier_name': instance.supplierName,
      'supplier_tier': instance.supplierTier,
      'dock_bay': instance.dockBay,
      'plant_location': instance.plantLocation,
      'logistics_carrier': instance.logisticsCarrier,
      'waybill_number': instance.waybillNumber,
      'is_expedited': instance.isExpedited,
      'responsible_user_name': instance.responsibleUserName,
      'packaging_directives': instance.packagingDirectives,
      'mtr_file_name': instance.mtrFileName,
      'mtr_file_size': instance.mtrFileSize,
      'custom_received_mass': instance.customReceivedMass,
      'custom_total_mass': instance.customTotalMass,
      'custom_received_percentage': instance.customReceivedPercentage,
    };

const _$PurchaseOrderStatusEnumMap = {
  PurchaseOrderStatus.draft: 'draft',
  PurchaseOrderStatus.inReview: 'in_review',
  PurchaseOrderStatus.submitted: 'submitted',
  PurchaseOrderStatus.confirmed: 'confirmed',
  PurchaseOrderStatus.partial: 'partial',
  PurchaseOrderStatus.received: 'received',
  PurchaseOrderStatus.cancelled: 'cancelled',
};
