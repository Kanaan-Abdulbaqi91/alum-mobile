import 'package:albar_mobile/core/router/app_routes.dart';
import 'package:albar_mobile/features/notifications/notification_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routeForNotification', () {
    test('routes sales order notifications accurately by type and entityId', () {
      expect(
        routeForNotification(
          entityType: 'sales_order',
          entityId: 'so-123',
          type: 'sales_order_assigned',
        ),
        AppRoutes.salesOrderPreparation('so-123'),
      );
      expect(
        routeForNotification(
          entityType: 'sales_order',
          entityId: 'so-123',
          type: 'sales_order_sent_to_painting',
        ),
        AppRoutes.salesOrderPainting('so-123'),
      );
      expect(
        routeForNotification(
          entityType: 'sales_order',
          entityId: 'so-123',
          type: 'sales_order_status_changed',
        ),
        AppRoutes.salesOrderDetail('so-123'),
      );
    });

    test('routes purchase orders, items, low_stock, and suppliers', () {
      expect(
        routeForNotification(entityType: 'purchase_order', entityId: 'po-9'),
        AppRoutes.purchaseOrderDetail('po-9'),
      );
      expect(
        routeForNotification(entityType: 'item', entityId: 'itm-4'),
        AppRoutes.inventoryDetail('itm-4'),
      );
      expect(
        routeForNotification(type: 'low_stock_alert'),
        AppRoutes.alerts,
      );
      expect(
        routeForNotification(entityType: 'supplier', entityId: 'sup-7'),
        '/suppliers/sup-7',
      );
    });
  });
}
