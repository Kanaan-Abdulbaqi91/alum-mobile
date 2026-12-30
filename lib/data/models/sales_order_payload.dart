/// Typed DTO for creating or updating a sales order.
///
/// Mirrors the payload shape expected by the backend:
/// POST /api/sales-orders  and  PUT /api/sales-orders/:id
class SalesOrderItemPayload {
  final String itemId;
  final int quantity;
  final int requestedQuantity;
  final double? height;
  final String? notes;

  const SalesOrderItemPayload({
    required this.itemId,
    required this.quantity,
    required this.requestedQuantity,
    this.height,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'quantity': quantity,
        'requestedQuantity': requestedQuantity,
        if (height != null) 'height': height,
        if (notes != null && notes!.isNotEmpty) 'notes': notes,
      };
}

class SalesOrderPayload {
  final String customerId;
  final String preparerId;
  final String? orderNumber;
  final String? notes;
  final bool isPainting;
  final String? colorId;
  final String? referenceOrderId;
  final List<SalesOrderItemPayload> items;

  const SalesOrderPayload({
    required this.customerId,
    required this.preparerId,
    this.orderNumber,
    this.notes,
    required this.isPainting,
    this.colorId,
    this.referenceOrderId,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'customerId': customerId,
        'preparerId': preparerId,
        if (orderNumber != null && orderNumber!.isNotEmpty)
          'orderNumber': orderNumber,
        'notes': notes ?? '',
        'isPainting': isPainting,
        'colorId': isPainting ? colorId : null,
        'referenceOrderId': referenceOrderId,
        'items': items.map((i) => i.toJson()).toList(),
      };
}
