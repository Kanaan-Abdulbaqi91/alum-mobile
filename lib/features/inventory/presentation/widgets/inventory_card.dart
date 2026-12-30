import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/item_model.dart';
import '../../theme/inventory_theme.dart';
import '../../../../core/network/api_config.dart';
import '../../../../core/localization/locale_provider.dart';

class InventoryCard extends ConsumerStatefulWidget {
  final ItemModel item;
  final VoidCallback onQuickTransfer;
  final VoidCallback onMoveBin;
  final VoidCallback onAdjustStock;
  final VoidCallback onInspectQASpecs;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onImageTap;

  const InventoryCard({
    super.key,
    required this.item,
    required this.onQuickTransfer,
    required this.onMoveBin,
    required this.onAdjustStock,
    required this.onInspectQASpecs,
    required this.onEdit,
    required this.onDelete,
    required this.onImageTap,
  });

  @override
  ConsumerState<InventoryCard> createState() => _InventoryCardState();
}

class _InventoryCardState extends ConsumerState<InventoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.item.isLowStock) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant InventoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.isLowStock && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.item.isLowStock && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleReorderPr() {
    // Navigate directly to the Purchase Order flow with item ID pre-attached
    context.push('/orders/purchase/form?itemId=${widget.item.id}');
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final locale = ref.watch(localeProvider);
    final displayName = item.getDisplayName(locale);
    final secondaryName = item.getSecondaryName(locale);

    final isLowStock = item.isLowStock;
    final isModerate = item.isModerateStock;

    // Status gauge color (Emerald for abundant/safe, Amber for moderate, Red for critical)
    final gaugeColor = isLowStock
        ? InventoryTheme.error
        : isModerate
            ? InventoryTheme.warning
            : InventoryTheme.success;

    // Resolve Image URL
    String? imageUrl = item.imagePath;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      if (!imageUrl.startsWith('http')) {
        imageUrl = '${ApiConfig.fileServerUrl}/$imageUrl';
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: InventoryTheme.cardDecoration(isLowStock: isLowStock),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (isLowStock)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 3.0,
                color: InventoryTheme.error,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Top Badges & Context Menu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // Bay Badge
                      if (item.location != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.secondaryFixed,
                            borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              item.location!.name.toUpperCase(),
                              style: InventoryTheme.labelSm(
                                color: InventoryTheme.onSecondaryFixed,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                      // Rack / Shelf Sub-badge
                      if (item.rackShelf != null && item.rackShelf!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              item.rackShelf!.toUpperCase(),
                              style: InventoryTheme.labelSm(
                                color: InventoryTheme.onSurfaceVariant,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                      // System / Alloy Grade Tag
                      if (item.system != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                          ),
                          child: Text(
                            item.system!.name.toUpperCase(),
                            style: InventoryTheme.labelSm(
                              color: InventoryTheme.secondary,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),

                      // Stock Health Badge: Critical Low Pulsing / Moderate / Safe Level
                      if (isLowStock)
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseAnimation.value,
                              child: child,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: InventoryTheme.errorContainer,
                              borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 13,
                                  color: InventoryTheme.onErrorContainer,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'CRITICAL LOW',
                                  style: InventoryTheme.labelSm(
                                    color: InventoryTheme.onErrorContainer,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (isModerate)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.warningContainer,
                            borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: InventoryTheme.warning,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'MODERATE',
                                style: InventoryTheme.labelSm(
                                  color: InventoryTheme.warningText,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.successContainer,
                            borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: InventoryTheme.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'SAFE LEVEL',
                                style: InventoryTheme.labelSm(
                                  color: InventoryTheme.successText,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // 3-dot context menu
                SizedBox(
                  width: 32,
                  height: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert,
                      size: 20,
                      color: InventoryTheme.outline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case 'edit':
                          widget.onEdit();
                          break;
                        case 'barcode':
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Print Barcode Label queued for ${item.effectiveCode}'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          break;
                        case 'adjust':
                          widget.onAdjustStock();
                          break;
                        case 'audit':
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Audit Trail: 14 lot movements logged for ${item.effectiveCode}'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          break;
                        case 'delete':
                          widget.onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Edit Item Details'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'barcode',
                        child: Row(
                          children: [
                            Icon(Icons.print_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Print Barcode Label'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'adjust',
                        child: Row(
                          children: [
                            Icon(Icons.tune, size: 18),
                            SizedBox(width: 10),
                            Text('Adjust Stock (Cycle Count)'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'audit',
                        child: Row(
                          children: [
                            Icon(Icons.history_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('View Audit History'),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: InventoryTheme.error),
                            SizedBox(width: 10),
                            Text('Delete Item', style: TextStyle(color: InventoryTheme.error)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 2. Product Presentation & Localized Hierarchy
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 56x56 dp Thumbnail Box
                GestureDetector(
                  onTap: widget.onImageTap,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: InventoryTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      border: Border.all(color: InventoryTheme.outlineVariant, width: 1.0),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl != null && imageUrl.isNotEmpty)
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildPlaceholderBlueprint(),
                          )
                        else
                          _buildPlaceholderBlueprint(),

                        // Subtle magnifying glass overlay hint
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Icon(Icons.zoom_in, size: 11, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Name & Code Hierarchy
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Primary Title
                      Text(
                        displayName,
                        style: InventoryTheme.headlineSm(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      // Secondary Localized Subtitle (Italic)
                      if (secondaryName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          secondaryName,
                          style: InventoryTheme.bodySm().copyWith(
                            fontStyle: FontStyle.italic,
                            color: InventoryTheme.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],

                      const SizedBox(height: 4),

                      // Monospaced Barcode / Company Code (LTR Isolate)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.qr_code_2_rounded,
                              size: 14,
                              color: InventoryTheme.outline,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                item.lotDetailsDisplay,
                                style: InventoryTheme.labelSm(
                                  color: InventoryTheme.onSurfaceVariant,
                                  weight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3. Visual Stock Level Meter & Telemetry Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isLowStock
                    ? InventoryTheme.errorContainer.withValues(alpha: 0.25)
                    : InventoryTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                border: Border.all(
                  color: isLowStock
                      ? InventoryTheme.error.withValues(alpha: 0.2)
                      : InventoryTheme.outlineVariant.withValues(alpha: 0.5),
                  width: 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Quantity Value & Condition Pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Value + Unit
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              item.formattedQuantity,
                              style: InventoryTheme.monoQuantity(
                                color: isLowStock ? InventoryTheme.error : InventoryTheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item.unitOfMeasure,
                              style: InventoryTheme.labelSm(
                                color: InventoryTheme.onSurfaceVariant,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Status Sub-Label Pill
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: InventoryTheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x06000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: gaugeColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  isLowStock
                                      ? 'Reorder Triggered'
                                      : isModerate
                                          ? 'Moderate Buffer'
                                          : 'Safe Level (Min ${(item.lowStockThreshold?.toInt() ?? 100)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: InventoryTheme.labelSm(
                                    color: isLowStock ? InventoryTheme.error : InventoryTheme.onSurface,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Capacity Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: item.capacityPercentage,
                      minHeight: 6,
                      backgroundColor: InventoryTheme.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(gaugeColor),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Threshold Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          isLowStock && item.lowStockThreshold != null
                              ? 'Threshold: ${item.lowStockThreshold!.toInt()} ${item.unitOfMeasure.toLowerCase()}'
                              : item.optimumCapacity != null
                                  ? 'Optimum: ${item.optimumCapacity!.toInt()} ${item.unitOfMeasure}'
                                  : 'Buffer: Nominal',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InventoryTheme.labelSm(
                            color: isLowStock ? InventoryTheme.error : InventoryTheme.outline,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isLowStock
                              ? '${item.capacityPercentageInt}% Stock Remaining'
                              : '${item.capacityPercentageInt}% Capacity Filled',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: InventoryTheme.labelSm(
                            color: isLowStock ? InventoryTheme.error : InventoryTheme.onSurfaceVariant,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 4. Technical Specs Tags (Coating, Dimensions, Weight)
            if (_hasTechnicalSpecs(item)) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (item.color != null)
                    _buildSpecTag(
                      leading: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _getColorDot(item.color!.name),
                          shape: BoxShape.circle,
                          border: Border.all(color: InventoryTheme.outlineVariant, width: 0.5),
                        ),
                      ),
                      label: item.color!.name,
                    ),
                  if (item.height != null && item.height! > 0)
                    _buildSpecTag(
                      icon: Icons.straighten_rounded,
                      label: '${item.height}m Length',
                    ),
                  if (item.metricWeight != null && item.metricWeight! > 0)
                    _buildSpecTag(
                      icon: Icons.scale_outlined,
                      label: '${item.metricWeight} kg/m',
                    ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // 5. Ergonomic Quick-Action Buttons (Minimum 44dp Touch Height)
            Row(
              children: [
                if (isLowStock) ...[
                  // Primary 1-Tap REORDER PR Action
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton.styleFrom(
                        backgroundColor: InventoryTheme.secondary,
                        foregroundColor: InventoryTheme.onSecondary,
                        elevation: 0,
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ).buildElevatedButton(
                        onPressed: _handleReorderPr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shopping_cart_checkout_rounded, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'REORDER PR',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: InventoryTheme.labelMd(
                                  color: InventoryTheme.onSecondary,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Auxiliary: MOVE BIN
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: InventoryTheme.surfaceContainerLow,
                        foregroundColor: InventoryTheme.onSurface,
                        side: const BorderSide(color: InventoryTheme.outlineVariant, width: 1.0),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: widget.onMoveBin,
                      child: Row(
                        children: [
                          const Icon(Icons.forklift, size: 18),
                          const SizedBox(width: 4),
                          Text('MOVE BIN', style: InventoryTheme.labelSm(color: InventoryTheme.onSurface)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Auxiliary: ADJUST STOCK (tune)
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: InventoryTheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                          side: const BorderSide(color: InventoryTheme.outlineVariant, width: 1.0),
                        ),
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 18, color: InventoryTheme.onSurface),
                      onPressed: widget.onAdjustStock,
                      tooltip: 'Adjust Stock (Cycle Count)',
                    ),
                  ),
                ] else ...[
                  // Nominal Stock Buttons
                  // Primary: QUICK TRANSFER
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: InventoryTheme.primary,
                          foregroundColor: InventoryTheme.onPrimary,
                          elevation: 0,
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: widget.onQuickTransfer,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.move_up_rounded, size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'QUICK TRANSFER',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: InventoryTheme.labelMd(
                                  color: InventoryTheme.onPrimary,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Auxiliary: MOVE BIN
                  SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: InventoryTheme.surfaceContainerLow,
                        foregroundColor: InventoryTheme.onSurface,
                        side: const BorderSide(color: InventoryTheme.outlineVariant, width: 1.0),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onPressed: widget.onMoveBin,
                      child: Row(
                        children: [
                          const Icon(Icons.forklift, size: 18),
                          const SizedBox(width: 4),
                          Text('MOVE BIN', style: InventoryTheme.labelSm(color: InventoryTheme.onSurface)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Auxiliary: INSPECT QA SPECS
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor: InventoryTheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
                          side: const BorderSide(color: InventoryTheme.outlineVariant, width: 1.0),
                        ),
                      ),
                      icon: const Icon(Icons.verified_outlined, size: 18, color: InventoryTheme.onSurface),
                      onPressed: widget.onInspectQASpecs,
                      tooltip: 'Inspect QA Specs',
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderBlueprint() {
    return Container(
      color: InventoryTheme.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.architecture_rounded,
          size: 28,
          color: InventoryTheme.secondary.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  bool _hasTechnicalSpecs(ItemModel item) {
    return item.color != null ||
        (item.height != null && item.height! > 0) ||
        (item.metricWeight != null && item.metricWeight! > 0);
  }

  Widget _buildSpecTag({Widget? leading, IconData? icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: InventoryTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(InventoryTheme.roundFour),
        border: Border.all(color: InventoryTheme.outlineVariant, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: InventoryTheme.outline),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: InventoryTheme.labelSm(
              color: InventoryTheme.onSurfaceVariant,
              weight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorDot(String colorName) {
    final lower = colorName.toLowerCase();
    if (lower.contains('white') || lower.contains('9016')) return Colors.white;
    if (lower.contains('black') || lower.contains('9005')) return const Color(0xFF1E293B);
    if (lower.contains('blue')) return const Color(0xFF38BDF8);
    if (lower.contains('mill') || lower.contains('silver')) return const Color(0xFFCBD5E1);
    if (lower.contains('amber') || lower.contains('bronze')) return const Color(0xFFF59E0B);
    return InventoryTheme.secondary;
  }
}

extension _ElevatedButtonStyleExtension on ButtonStyle {
  Widget buildElevatedButton({required VoidCallback onPressed, required Widget child}) {
    return ElevatedButton(
      style: this,
      onPressed: onPressed,
      child: child,
    );
  }
}
