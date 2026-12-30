import 'package:albar_mobile/core/auth/rbac.dart';
import 'package:albar_mobile/data/models/user.dart';
import 'package:albar_mobile/features/inventory/data/models/quantity_adjustment_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Inventory Quantity Adjustments & RBAC', () {
    test('inventory:approve ceiling allows super_admin, admin, manager only', () {
      expect(isWithinRoleCeiling(UserRole.superAdmin, 'inventory:approve'), isTrue);
      expect(isWithinRoleCeiling(UserRole.admin, 'inventory:approve'), isTrue);
      expect(isWithinRoleCeiling(UserRole.manager, 'inventory:approve'), isTrue);
      expect(isWithinRoleCeiling(UserRole.operation, 'inventory:approve'), isFalse);
      expect(isWithinRoleCeiling(UserRole.reviewer, 'inventory:approve'), isFalse);
      expect(isWithinRoleCeiling(UserRole.preparer, 'inventory:approve'), isFalse);
    });

    test('QuantityAdjustmentsResponse parses API payload including isStale', () {
      final res = QuantityAdjustmentsResponse.fromJson({
        'pendingCount': 2,
        'pagination': {'page': 1, 'limit': 20, 'total': 2, 'totalPages': 1},
        'adjustments': [
          {
            'id': 'adj-1',
            'itemId': 'item-1',
            'item': {
              'id': 'item-1',
              'nameEn': 'Profile 7000',
              'code': 'KL-7000',
              'currentQuantity': 95,
              'lowStockThreshold': 20,
            },
            'adjustmentType': 'delta',
            'quantityBeforeRequest': 100,
            'delta': -10,
            'requestedQuantity': 90,
            'reasonCategory': 'damaged_scrap',
            'notes': 'Damaged during transport',
            'status': 'pending',
            'requestedBy': 'u-1',
            'requestedByName': 'Ops Staff',
            'createdAt': '2026-12-29T10:00:00Z',
            'isStale': true,
          },
        ],
      });

      expect(res.pendingCount, 2);
      expect(res.adjustments.length, 1);
      final adj = res.adjustments.first;
      expect(adj.isPending, isTrue);
      expect(adj.isStale, isTrue);
      expect(adj.signedDelta, '-10');
      expect(adj.item?.code, 'KL-7000');
      expect(adjustmentReasonLabel(adj.reasonCategory), 'Damaged / Scrap');
    });
  });
}
