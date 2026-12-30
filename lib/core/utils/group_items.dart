/// Shared item-grouping utility mirroring `frontend/src/lib/group-items.ts`
/// and `backend/src/routes/sales-orders.ts`'s `computeGroupKey`.
library;

const String kUngroupedKey = '__ungrouped__';
const String kPendingGroupKey = '__pending__';

class ItemGroupInfo {
  final String? id;
  final String? name;

  const ItemGroupInfo({this.id, this.name});
}

class ItemGroupBucket<T> {
  final String key;
  final String label;
  final String? groupId;
  final bool isUngrouped;
  final bool isPending;
  final List<T> items;

  const ItemGroupBucket({
    required this.key,
    required this.label,
    this.groupId,
    this.isUngrouped = false,
    this.isPending = false,
    required this.items,
  });
}

/// Canonical group key matching backend `computeGroupKey(groupId, groupName)`.
String computeGroupKey(String? groupId, String? groupName) {
  final trimmed = (groupName ?? '').trim();
  if (trimmed.isEmpty) return kUngroupedKey;
  if (groupId != null && groupId.trim().isNotEmpty) {
    return 'id:${groupId.trim()}';
  }
  return 'name:${trimmed.toLowerCase()}';
}

/// Groups items by their item group:
/// 1. Named groups sorted alphabetically (case-insensitive)
/// 2. Ungrouped bucket (`__ungrouped__`), always after named groups
/// 3. Optional pending-selection bucket (`__pending__`), always last
List<ItemGroupBucket<T>> groupByItemGroup<T>(
  List<T> items, {
  required String ungroupedLabel,
  String pendingLabel = 'Pending Selection',
  bool Function(T item)? isPending,
  required ItemGroupInfo Function(T item) getGroupInfo,
}) {
  final namedMap = <String, _MutableBucket<T>>{};
  final ungroupedItems = <T>[];
  final pendingItems = <T>[];

  for (final item in items) {
    if (isPending != null && isPending(item)) {
      pendingItems.add(item);
      continue;
    }

    final info = getGroupInfo(item);
    final trimmedName = (info.name ?? '').trim();

    if (trimmedName.isEmpty) {
      ungroupedItems.add(item);
      continue;
    }

    final bucketKey = computeGroupKey(info.id, trimmedName);
    final existing = namedMap[bucketKey];
    if (existing != null) {
      existing.items.add(item);
    } else {
      namedMap[bucketKey] = _MutableBucket<T>(
        key: bucketKey,
        label: trimmedName,
        groupId: (info.id != null && info.id!.trim().isNotEmpty) ? info.id!.trim() : null,
        items: [item],
      );
    }
  }

  final sortedNamed = namedMap.values.toList()
    ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));

  final result = <ItemGroupBucket<T>>[
    for (final b in sortedNamed)
      ItemGroupBucket<T>(
        key: b.key,
        label: b.label,
        groupId: b.groupId,
        items: List<T>.unmodifiable(b.items),
      ),
  ];

  if (ungroupedItems.isNotEmpty) {
    result.add(
      ItemGroupBucket<T>(
        key: kUngroupedKey,
        label: ungroupedLabel,
        groupId: null,
        isUngrouped: true,
        items: List<T>.unmodifiable(ungroupedItems),
      ),
    );
  }

  if (pendingItems.isNotEmpty) {
    result.add(
      ItemGroupBucket<T>(
        key: kPendingGroupKey,
        label: pendingLabel,
        groupId: null,
        isPending: true,
        items: List<T>.unmodifiable(pendingItems),
      ),
    );
  }

  return result;
}

class _MutableBucket<T> {
  final String key;
  final String label;
  final String? groupId;
  final List<T> items;

  _MutableBucket({
    required this.key,
    required this.label,
    required this.groupId,
    required this.items,
  });
}
