import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/lookup_models.dart';
import '../../data/repositories/inventory_repository.dart';

// Lookup Providers
final locationsProvider = FutureProvider<List<LocationModel>>((ref) {
  return ref.watch(inventoryRepositoryProvider).getLocations();
});

final systemsProvider = FutureProvider<List<SystemModel>>((ref) {
  return ref.watch(inventoryRepositoryProvider).getSystems();
});

final colorsProvider = FutureProvider<List<ColorModel>>((ref) {
  return ref.watch(inventoryRepositoryProvider).getColors();
});

final groupsProvider = FutureProvider<List<GroupModel>>((ref) {
  return ref.watch(inventoryRepositoryProvider).getGroups();
});

// State for active filters
class InventoryFilters {
  final String? search;
  final String? locationId;
  final String? systemId;
  final String? colorId;
  final String? groupId;

  InventoryFilters({
    this.search,
    this.locationId,
    this.systemId,
    this.colorId,
    this.groupId,
  });

  InventoryFilters copyWith({
    String? search,
    String? locationId,
    String? systemId,
    String? colorId,
    String? groupId,
    bool clearSearch = false,
    bool clearLocation = false,
    bool clearSystem = false,
    bool clearColor = false,
    bool clearGroup = false,
  }) {
    return InventoryFilters(
      search: clearSearch ? null : search ?? this.search,
      locationId: clearLocation ? null : locationId ?? this.locationId,
      systemId: clearSystem ? null : systemId ?? this.systemId,
      colorId: clearColor ? null : colorId ?? this.colorId,
      groupId: clearGroup ? null : groupId ?? this.groupId,
    );
  }

  bool get hasAnyFilter =>
      (search != null && search!.isNotEmpty) ||
      locationId != null ||
      systemId != null ||
      colorId != null ||
      groupId != null;
}

class InventoryFiltersNotifier extends Notifier<InventoryFilters> {
  @override
  InventoryFilters build() => InventoryFilters();

  void updateSearch(String query) {
    state = state.copyWith(search: query, clearSearch: query.isEmpty);
  }

  void updateFilters({String? locationId, String? systemId, String? colorId, String? groupId}) {
    state = state.copyWith(
      locationId: locationId,
      systemId: systemId,
      colorId: colorId,
      groupId: groupId,
      clearLocation: locationId == null,
      clearSystem: systemId == null,
      clearColor: colorId == null,
      clearGroup: groupId == null,
    );
  }

  void clearAll() {
    state = InventoryFilters();
  }
}

final inventoryFiltersProvider = NotifierProvider<InventoryFiltersNotifier, InventoryFilters>(
  () => InventoryFiltersNotifier(),
);
