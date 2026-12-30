import 'package:flutter/material.dart';
import '../../theme/inventory_theme.dart';

class InventorySortSheet extends StatelessWidget {
  final String currentSortBy;
  final String currentSortOrder;
  final void Function(String sortBy, String sortOrder) onSelectSort;

  const InventorySortSheet({
    super.key,
    required this.currentSortBy,
    required this.currentSortOrder,
    required this.onSelectSort,
  });

  static Future<void> show(
    BuildContext context, {
    required String currentSortBy,
    required String currentSortOrder,
    required void Function(String sortBy, String sortOrder) onSelectSort,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => InventorySortSheet(
        currentSortBy: currentSortBy,
        currentSortOrder: currentSortOrder,
        onSelectSort: onSelectSort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      {'id': 'critical', 'order': 'asc', 'label': 'CRITICAL LOW STOCK FIRST', 'icon': Icons.warning_amber_rounded},
      {'id': 'quantity', 'order': 'desc', 'label': 'QUANTITY: HIGH TO LOW', 'icon': Icons.arrow_downward_rounded},
      {'id': 'quantity', 'order': 'asc', 'label': 'QUANTITY: LOW TO HIGH', 'icon': Icons.arrow_upward_rounded},
      {'id': 'bay', 'order': 'asc', 'label': 'STORAGE BAY (A → Z)', 'icon': Icons.warehouse_outlined},
      {'id': 'code', 'order': 'asc', 'label': 'SKU / LOT CODE (A → Z)', 'icon': Icons.qr_code_2_rounded},
      {'id': 'name', 'order': 'asc', 'label': 'ITEM NAME (A → Z)', 'icon': Icons.sort_by_alpha_rounded},
    ];

    return Material(
      color: InventoryTheme.surfaceContainerLowest,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: SafeArea(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: InventoryTheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Sort Inventory Feed', style: InventoryTheme.headlineSm()),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Options
            ...options.map((opt) {
              final isSelected = currentSortBy == opt['id'] && currentSortOrder == opt['order'];
              return ListTile(
                leading: Icon(
                  opt['icon'] as IconData,
                  color: isSelected ? InventoryTheme.secondary : InventoryTheme.outline,
                  size: 22,
                ),
                title: Text(
                  opt['label'] as String,
                  style: InventoryTheme.labelMd(
                    color: isSelected ? InventoryTheme.secondary : InventoryTheme.onSurface,
                    weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle_rounded, color: InventoryTheme.secondary, size: 20)
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
                onTap: () {
                  onSelectSort(opt['id'] as String, opt['order'] as String);
                  Navigator.of(context).pop();
                },
              );
            }),
          ],
        ),
      ),
    ),
  );
}
}
