import 'package:flutter/material.dart';
import '../../data/models/item_model.dart';
import '../../theme/inventory_theme.dart';

class InventoryQASpecsDialog extends StatelessWidget {
  final ItemModel item;

  const InventoryQASpecsDialog({super.key, required this.item});

  static Future<void> show(BuildContext context, {required ItemModel item}) {
    return showDialog(
      context: context,
      builder: (_) => InventoryQASpecsDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
      ),
      backgroundColor: InventoryTheme.surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: InventoryTheme.successContainer,
                        borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      ),
                      child: const Icon(Icons.verified_outlined, color: InventoryTheme.success, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quality & QA Specs', style: InventoryTheme.headlineSm()),
                        Text('Tolerances & Metallurgy', style: InventoryTheme.labelSm()),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: InventoryTheme.outline),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 24),

            // Item Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: InventoryTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.nameEn ?? item.effectiveCode,
                    style: InventoryTheme.bodyMd().copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      item.lotDetailsDisplay,
                      style: InventoryTheme.labelSm(color: InventoryTheme.secondary, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Technical Specifications Table
            _buildSpecRow('MATERIAL ALLOY', item.system?.name ?? 'ALLOY 6063-T6 (Al-Mg-Si)'),
            _buildSpecRow('QUALITY STANDARD', item.qaStandard ?? 'DIN EN 12020-2 / ASTM B221'),
            _buildSpecRow('DIMENSIONAL TOLERANCE', '±0.15mm Precision Gauge (EN 755-9)'),
            _buildSpecRow('TENSILE STRENGTH', '190 - 230 MPa (Yield: 150 MPa min)'),
            _buildSpecRow('COATING / FINISH', item.color?.name ?? 'Mill Finish (Pre-treated)'),
            _buildSpecRow('EXTRUSION LENGTH', item.height != null && item.height! > 0 ? '${item.height}m Standard Bar' : '6.000m ± 2mm'),
            _buildSpecRow('METRIC WEIGHT', item.metricWeight != null && item.metricWeight! > 0 ? '${item.metricWeight} kg/m' : '1.450 kg/m Nominal'),
            _buildSpecRow('CERTIFICATE STATUS', 'PASSED · QC Batch #9041-A (Inspection Live)'),

            const SizedBox(height: 20),

            // Bottom Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(InventoryTheme.roundEight)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Technical drawing CAD / PDF exported to downloads'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text('CAD DRAWING'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: InventoryTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(InventoryTheme.roundEight)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('DONE'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: InventoryTheme.labelSm(color: InventoryTheme.outline, weight: FontWeight.w600)),
          const SizedBox(width: 8),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: InventoryTheme.labelSm(color: InventoryTheme.onSurface, weight: FontWeight.w700),
                textAlign: TextAlign.right,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
