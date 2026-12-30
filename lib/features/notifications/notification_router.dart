import '../../core/router/app_routes.dart';

/// Resolves a notification's backend `entityType` / `entityId` / `actionUrl`
/// into a canonical mobile GoRouter destination.
String routeForNotification({
  String? entityType,
  String? entityId,
  String? type,
  String? actionUrl,
}) {
  final normEntity = (entityType ?? '').trim().toLowerCase();
  final normType = (type ?? '').trim().toLowerCase();
  final id = (entityId ?? '').trim();

  if (normEntity == 'inventory_adjustment' ||
      normType.contains('inventory_adjustment')) {
    return '/inventory?tab=adjustments';
  }

  if (normEntity == 'sales_order' || normType.contains('sales_order')) {
    if (normType == 'sales_order_sent_to_painting' && id.isNotEmpty) {
      return AppRoutes.salesOrderPainting(id);
    }
    if (normType == 'sales_order_assigned' && id.isNotEmpty) {
      return AppRoutes.salesOrderPreparation(id);
    }
    if (id.isNotEmpty) return AppRoutes.salesOrderDetail(id);
    return AppRoutes.salesOrdersList();
  }

  if (normEntity == 'purchase_order' || normType.contains('purchase_order')) {
    if (id.isNotEmpty) return AppRoutes.purchaseOrderDetail(id);
    return AppRoutes.purchaseOrdersList();
  }

  if (normEntity == 'item' || normType.contains('low_stock') || normType.contains('alert')) {
    if (id.isNotEmpty && normEntity == 'item') {
      return AppRoutes.inventoryDetail(id);
    }
    return AppRoutes.alerts;
  }

  if (normEntity == 'customer') return AppRoutes.customers;
  if (normEntity == 'supplier') {
    return id.isNotEmpty ? '/suppliers/$id' : AppRoutes.suppliers;
  }
  if (normEntity == 'user') return AppRoutes.users;

  if (actionUrl != null && actionUrl.startsWith('/')) {
    return actionUrl;
  }

  return AppRoutes.notifications;
}
