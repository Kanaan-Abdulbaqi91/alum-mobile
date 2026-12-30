import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/rbac.dart';
import '../../../../data/repositories/lookup_repository.dart';
import '../../data/models/lookup_item.dart';

/// Fetches live record counts for all readable lookup tables in parallel.
final lookupCountsProvider = FutureProvider.autoDispose<Map<LookupTable, int>>((ref) async {
  final repo = ref.watch(lookupRepositoryProvider);
  final rbac = ref.watch(rbacProvider);
  final counts = <LookupTable, int>{};

  await Future.wait(
    LookupTable.values.map((table) async {
      if (!rbac.can('${table.permissionPrefix}:read')) return;
      try {
        final items = await repo.list(table);
        counts[table] = items.length;
      } catch (_) {
        counts[table] = 0;
      }
    }),
  );

  return counts;
});

/// Per-table AsyncNotifier supporting list, create, update, and delete with
/// automatic count invalidation.
final lookupListProvider =
    AsyncNotifierProvider.family<LookupListNotifier, List<LookupItem>, LookupTable>(
  LookupListNotifier.new,
);

class LookupListNotifier extends AsyncNotifier<List<LookupItem>> {
  LookupListNotifier(this.table);

  final LookupTable table;

  LookupRepository get _repo => ref.read(lookupRepositoryProvider);

  @override
  Future<List<LookupItem>> build() async {
    return _repo.list(table);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repo.list(table));
    ref.invalidate(lookupCountsProvider);
  }

  Future<LookupItem> createItem({
    required String name,
    String? unitOfMeasurement,
  }) async {
    final created = await _repo.create(
      table,
      name: name,
      unitOfMeasurement: unitOfMeasurement,
    );
    final current = state.value ?? const <LookupItem>[];
    final next = [...current, created]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = AsyncValue.data(next);
    ref.invalidate(lookupCountsProvider);
    return created;
  }

  Future<LookupItem> updateItem(
    String id, {
    required String name,
    String? unitOfMeasurement,
  }) async {
    final updated = await _repo.update(
      table,
      id,
      name: name,
      unitOfMeasurement: unitOfMeasurement,
    );
    final current = state.value ?? const <LookupItem>[];
    final next = current.map((i) => i.id == id ? updated : i).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    state = AsyncValue.data(next);
    return updated;
  }

  Future<void> deleteItem(String id) async {
    await _repo.delete(table, id);
    final current = state.value ?? const <LookupItem>[];
    state = AsyncValue.data(current.where((i) => i.id != id).toList());
    ref.invalidate(lookupCountsProvider);
  }
}
