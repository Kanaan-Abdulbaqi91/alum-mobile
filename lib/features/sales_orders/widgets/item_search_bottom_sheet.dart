import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/inventory_item.dart';
import '../../../data/repositories/inventory_repository.dart';
import 'search_bottom_sheet.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';

class ItemSearchBottomSheet extends ConsumerWidget {
  final void Function(InventoryItem item, String displayName)? onItemSelected;

  const ItemSearchBottomSheet({super.key, this.onItemSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final inventoryRepo = ref.read(inventoryRepositoryProvider);

    return SearchBottomSheet<InventoryItem>(
      title: l10n.addItems,
      hintText: 'Search items...',
      searchFn: (query) => inventoryRepo.searchItems(query),
      itemBuilder: (context, item) {
        final availableQty = item.availableQty.toInt();
        final isOutOfStock = availableQty <= 0;
        
        final String displayName;
        if (item.nameEn.isNotEmpty) {
          displayName = item.nameEn;
        } else if (item.nameAr.isNotEmpty) {
          displayName = item.nameAr;
        } else if (item.nameHe.isNotEmpty) {
          displayName = item.nameHe;
        } else if (item.code.isNotEmpty) {
          displayName = item.code;
        } else {
          displayName = 'Item #${item.id.length > 8 ? item.id.substring(0, 8) : item.id}';
        }

        return InkWell(
          onTap: () {
            if (onItemSelected != null) {
              onItemSelected!(item, displayName);
            }
            Navigator.pop(context);
          },
          child: Opacity(
            opacity: isOutOfStock ? 0.5 : 1.0,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Thumbnail
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDim,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.imagePath != null && item.imagePath!.isNotEmpty
                      ? Image.network(
                          item.imagePath!.startsWith('http')
                              ? item.imagePath!
                              : '${ApiConfig.baseUrl}${item.imagePath}',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_outlined, color: AppColors.textMuted),
                        )
                      : const Icon(Icons.image_outlined, color: AppColors.textMuted),
                ),
                const SizedBox(width: 12),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (item.code.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceDim,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.code,
                                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (item.location.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceDim,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on, size: 10, color: AppColors.textMuted),
                                  const SizedBox(width: 2),
                                  Text(
                                    item.location,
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
                
                // Stock indicator
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isOutOfStock ? 'Out of Stock' : '$availableQty available',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isOutOfStock ? AppColors.statusCancelledText : AppColors.statusCompletedText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  }
}
