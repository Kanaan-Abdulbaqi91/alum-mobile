import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/inventory_filter_provider.dart';
import '../providers/inventory_provider.dart';

class InventoryFilterSheet extends ConsumerWidget {
  const InventoryFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(inventoryFiltersProvider);
    final notifier = ref.read(inventoryFiltersProvider.notifier);

    final locationsAsync = ref.watch(locationsProvider);
    final systemsAsync = ref.watch(systemsProvider);
    final colorsAsync = ref.watch(colorsProvider);
    final groupsAsync = ref.watch(groupsProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              if (filters.hasAnyFilter)
                TextButton(
                  onPressed: () {
                    notifier.clearAll();
                    ref.read(inventoryProvider.notifier).clearAdvancedFilters();
                  },
                  child: const Text('Clear All'),
                )
            ],
          ),
          const SizedBox(height: 16),
          // Location
          _buildDropdown<String>(
            label: 'Location',
            value: filters.locationId,
            items: locationsAsync.value?.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList() ?? [],
            onChanged: (val) => notifier.updateFilters(
              locationId: val,
              systemId: filters.systemId,
              colorId: filters.colorId,
              groupId: filters.groupId,
            ),
            isLoading: locationsAsync.isLoading,
          ),
          const SizedBox(height: 12),
          // System
          _buildDropdown<String>(
            label: 'System',
            value: filters.systemId,
            items: systemsAsync.value?.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList() ?? [],
            onChanged: (val) => notifier.updateFilters(
              locationId: filters.locationId,
              systemId: val,
              colorId: filters.colorId,
              groupId: filters.groupId,
            ),
            isLoading: systemsAsync.isLoading,
          ),
          const SizedBox(height: 12),
          // Color
          _buildDropdown<String>(
            label: 'Color',
            value: filters.colorId,
            items: colorsAsync.value?.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList() ?? [],
            onChanged: (val) => notifier.updateFilters(
              locationId: filters.locationId,
              systemId: filters.systemId,
              colorId: val,
              groupId: filters.groupId,
            ),
            isLoading: colorsAsync.isLoading,
          ),
          const SizedBox(height: 12),
          // Group
          _buildDropdown<String>(
            label: 'Group',
            value: filters.groupId,
            items: groupsAsync.value?.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))).toList() ?? [],
            onChanged: (val) => notifier.updateFilters(
              locationId: filters.locationId,
              systemId: filters.systemId,
              colorId: filters.colorId,
              groupId: val,
            ),
            isLoading: groupsAsync.isLoading,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              ref.read(inventoryProvider.notifier).setAdvancedFilters(
                    systemId: filters.systemId,
                    locationId: filters.locationId,
                    colorId: filters.colorId,
                    groupId: filters.groupId,
                  );
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required bool isLoading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        isLoading
            ? const Center(child: CircularProgressIndicator())
            : DropdownButtonFormField<T>(
                initialValue: value,
                decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                items: [
                  DropdownMenuItem<T>(value: null, child: const Text('All')),
                  ...items,
                ],
                onChanged: onChanged,
              ),
      ],
    );
  }
}
