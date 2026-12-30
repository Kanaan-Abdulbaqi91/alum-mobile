import 'package:flutter/material.dart';
import '../../../core/network/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../sales_order_form_provider.dart';
import 'image_viewer_dialog.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';

class OrderItemCard extends StatelessWidget {
  final SalesOrderFormItem item;
  final String? stockError;
  final VoidCallback onSelectTap;
  final VoidCallback onClearTap;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<int> onRequestedQuantityChanged;
  final ValueChanged<double?> onHeightChanged;
  final VoidCallback onDelete;

  const OrderItemCard({
    super.key,
    required this.item,
    this.stockError,
    required this.onSelectTap,
    required this.onClearTap,
    required this.onQuantityChanged,
    required this.onRequestedQuantityChanged,
    required this.onHeightChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasItem = item.itemId.isNotEmpty;

    if (!hasItem) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onSelectTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.search, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Select Item...', // Consider translating if needed
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: stockError != null ? AppColors.statusCancelledBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with item info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.surfaceDim,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                // Thumbnail
                GestureDetector(
                  onTap: () {
                    if (item.imagePath != null) {
                      showDialog(
                        context: context,
                        builder: (_) => ImageViewerDialog(
                          imageUrl: '${ApiConfig.baseUrl}${item.imagePath}',
                          heroTag: 'item-${item.itemId}',
                        ),
                      );
                    }
                  },
                  child: Hero(
                    tag: 'item-${item.itemId}',
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.imagePath != null
                          ? Image.network(
                              '${ApiConfig.baseUrl}${item.imagePath}',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: AppColors.textMuted),
                            )
                          : const Icon(Icons.image_outlined, color: AppColors.textMuted),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Item Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (item.code != null && item.code!.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.code!,
                                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (item.locationName != null && item.locationName!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on, size: 10, color: AppColors.textMuted),
                                  const SizedBox(width: 2),
                                  Text(
                                    item.locationName!,
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Clear button
                IconButton(
                  icon: const Icon(Icons.edit, size: 20, color: AppColors.textMuted),
                  onPressed: onClearTap,
                  tooltip: 'Change Item',
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: AppColors.statusCancelledBorder),
                  onPressed: onDelete,
                  tooltip: 'Remove',
                ),
              ],
            ),
          ),
          
          // Inputs
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quantity
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: item.quantity.toString(),
                        decoration: InputDecoration(
                          labelText: l10n.qty,
                          isDense: true,
                          errorText: stockError,
                          errorMaxLines: 2,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) => onQuantityChanged(int.tryParse(val) ?? 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Requested Quantity
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: item.requestedQuantity.toString(),
                        decoration: InputDecoration(
                          labelText: l10n.reqQty,
                          isDense: true,
                          fillColor: AppColors.statusReviewBg,
                          filled: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) => onRequestedQuantityChanged(int.tryParse(val) ?? 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Height
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: item.height?.toString() ?? '',
                        decoration: InputDecoration(
                          labelText: l10n.height,
                          isDense: true,
                          hintText: '0.00',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (val) => onHeightChanged(double.tryParse(val)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
