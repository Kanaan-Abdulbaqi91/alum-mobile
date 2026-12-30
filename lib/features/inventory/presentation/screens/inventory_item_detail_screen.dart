import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/albar_page_layout.dart';
import '../../../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../../../core/widgets/permission_gate.dart';
import '../../data/models/item_model.dart';
import '../../data/repositories/inventory_repository.dart';
import '../providers/inventory_provider.dart';

final inventoryItemDetailProvider =
    FutureProvider.autoDispose.family<ItemModel?, String>((ref, id) async {
  return ref.watch(inventoryRepositoryProvider).getItemById(id);
});

class InventoryItemDetailScreen extends ConsumerWidget {
  final String itemId;

  const InventoryItemDetailScreen({super.key, required this.itemId});

  String _displayName(ItemModel item) {
    final en = item.nameEn?.trim() ?? '';
    if (en.isNotEmpty) return en;
    final ar = item.nameAr?.trim() ?? '';
    if (ar.isNotEmpty) return ar;
    final he = item.nameHe?.trim() ?? '';
    if (he.isNotEmpty) return he;
    return item.effectiveCode;
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, ItemModel item) async {
    final confirmed = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Delete "${_displayName(item)}"?',
      message: 'This will deactivate the inventory item. Linked orders will retain historical records.',
      confirmLabel: 'Delete Item',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.danger,
      icon: Icons.delete_outline_rounded,
    );
    if (confirmed?.confirmed != true || !context.mounted) return;

    try {
      await ref.read(inventoryRepositoryProvider).deleteItem(item.id);
      ref.read(inventoryProvider.notifier).refresh();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item deleted successfully.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(inventoryItemDetailProvider(itemId));

    return AlbarPageLayout(
      title: 'Item Details',
      moduleTag: 'INVENTORY',
      scrollable: false,
      body: itemAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final apiErr = AppApiException.fromError(err);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppColors.errorRed),
                  const SizedBox(height: 12),
                  Text(apiErr.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(inventoryItemDetailProvider(itemId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
        data: (item) {
          if (item == null) {
            return const Center(child: Text('Item not found.'));
          }
          final available = (item.quantity - item.reservedQuantity).clamp(0.0, double.infinity);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(inventoryItemDetailProvider(itemId));
              await ref.read(inventoryItemDetailProvider(itemId).future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 0,
                  color: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      item.effectiveCode,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _displayName(item),
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (item.isLowStock)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFFECACA)),
                                ),
                                child: const Text(
                                  'LOW STOCK',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            _MetricTile('Total Stock', item.quantity.toStringAsFixed(1)),
                            _MetricTile('Reserved', item.reservedQuantity.toStringAsFixed(1)),
                            _MetricTile('Available', available.toStringAsFixed(1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  color: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SPECIFICATIONS & REGISTRIES',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textMuted,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _SpecRow('System', item.system?.name ?? '—'),
                        _SpecRow('Location / Bay', item.location?.name ?? '—'),
                        _SpecRow('Color / Finish', item.color?.name ?? '—'),
                        _SpecRow('Group', item.group?.name ?? '—'),
                        _SpecRow('Metric Weight', '${item.metricWeight?.toStringAsFixed(3) ?? '—'} kg/m'),
                        _SpecRow('Length', '${item.height?.toStringAsFixed(2) ?? '—'} m'),
                        _SpecRow('Low-Stock Threshold', item.lowStockThreshold?.toStringAsFixed(1) ?? '—'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: PermissionGate(
                        permission: 'inventory:update',
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(AppRoutes.inventoryEdit, extra: item),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Item'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    PermissionGate(
                      permission: 'inventory:delete',
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.statusCancelledBorder,
                          side: const BorderSide(color: AppColors.statusCancelledBorder),
                        ),
                        onPressed: () => _confirmDelete(context, ref, item),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  const _MetricTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text),
          ),
        ],
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  const _SpecRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}
