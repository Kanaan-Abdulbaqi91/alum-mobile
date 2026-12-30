import 'package:albar_mobile/core/utils/group_items.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestRow {
  final String id;
  final String? groupId;
  final String? groupName;
  final bool pending;

  const _TestRow(this.id, {this.groupId, this.groupName, this.pending = false});
}

void main() {
  group('groupByItemGroup', () {
    test('computeGroupKey matches backend key rules', () {
      expect(computeGroupKey('uuid-1', 'Profiles'), 'id:uuid-1');
      expect(computeGroupKey(null, '  Hardware '), 'name:hardware');
      expect(computeGroupKey('uuid-1', '   '), kUngroupedKey);
      expect(computeGroupKey(null, null), kUngroupedKey);
    });

    test('sorts named groups alphabetically, then ungrouped, then pending', () {
      const rows = [
        _TestRow('p1', pending: true),
        _TestRow('u1'),
        _TestRow('z1', groupId: 'g-z', groupName: 'Zinc Brackets'),
        _TestRow('a1', groupId: 'g-a', groupName: 'Aluminum Profiles'),
        _TestRow('a2', groupId: 'g-a', groupName: 'Aluminum Profiles'),
        _TestRow('b1', groupName: 'Billets'),
      ];

      final buckets = groupByItemGroup<_TestRow>(
        rows,
        ungroupedLabel: 'Ungrouped',
        pendingLabel: 'Pending Selection',
        isPending: (r) => r.pending,
        getGroupInfo: (r) => ItemGroupInfo(id: r.groupId, name: r.groupName),
      );

      expect(buckets.map((b) => b.key).toList(), [
        'id:g-a',
        'name:billets',
        'id:g-z',
        kUngroupedKey,
        kPendingGroupKey,
      ]);
      expect(buckets[0].items.length, 2);
      expect(buckets[3].isUngrouped, isTrue);
      expect(buckets[4].isPending, isTrue);
    });
  });
}
