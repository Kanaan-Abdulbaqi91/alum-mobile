import 'package:flutter/material.dart';
import '../../data/models/item_model.dart';
import '../../theme/inventory_theme.dart';
import '../../../../core/network/api_config.dart';

class InventoryImageLightbox extends StatelessWidget {
  final ItemModel item;

  const InventoryImageLightbox({super.key, required this.item});

  static void show(BuildContext context, ItemModel item) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withValues(alpha: 0.88),
        pageBuilder: (context, animation, secondaryAnimation) => InventoryImageLightbox(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? imageUrl = item.imagePath;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      if (!imageUrl.startsWith('http')) {
        imageUrl = '${ApiConfig.fileServerUrl}/$imageUrl';
      }
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            // Interactive Pan & Zoom Area
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Hero(
                  tag: 'item_img_${item.id}',
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => _buildFallbackIcon(),
                        )
                      : _buildFallbackIcon(),
                ),
              ),
            ),

            // Top Bar
            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nameEn ?? item.effectiveCode,
                          style: InventoryTheme.headlineSm(color: Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            item.lotDetailsDisplay,
                            style: InventoryTheme.labelSm(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white24,
                    ),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Bottom Specs Pill
            Positioned(
              bottom: 24,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12, width: 1),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetaColumn('STORAGE BAY', item.location?.name ?? 'UNASSIGNED'),
                    _buildMetaColumn('SYSTEM/ALLOY', item.system?.name ?? '--'),
                    _buildMetaColumn('ON-HAND STOCK', '${item.formattedQuantity} ${item.unitOfMeasure}'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackIcon() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.architecture_rounded, size: 72, color: InventoryTheme.anodizedCyan),
          SizedBox(height: 12),
          Text(
            'Industrial Blueprint Specimen',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaColumn(String title, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: InventoryTheme.labelSm(color: Colors.white54, weight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
