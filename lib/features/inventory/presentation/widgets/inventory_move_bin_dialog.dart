import 'package:flutter/material.dart';
import '../../data/models/item_model.dart';
import '../../theme/inventory_theme.dart';

class InventoryMoveBinDialog extends StatefulWidget {
  final ItemModel item;
  final void Function(String targetBay, String rackShelf) onConfirm;

  const InventoryMoveBinDialog({
    super.key,
    required this.item,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required ItemModel item,
    required void Function(String targetBay, String rackShelf) onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (_) => InventoryMoveBinDialog(item: item, onConfirm: onConfirm),
    );
  }

  @override
  State<InventoryMoveBinDialog> createState() => _InventoryMoveBinDialogState();
}

class _InventoryMoveBinDialogState extends State<InventoryMoveBinDialog> {
  late TextEditingController _bayController;
  late TextEditingController _rackController;
  late TextEditingController _forkliftIdController;

  @override
  void initState() {
    super.initState();
    _bayController = TextEditingController(text: widget.item.location?.name ?? 'BAY B-08');
    _rackController = TextEditingController(text: widget.item.rackShelf ?? 'RACK 02-C');
    _forkliftIdController = TextEditingController(text: 'FL-04 (Haddad · Zone A)');
  }

  @override
  void dispose() {
    _bayController.dispose();
    _rackController.dispose();
    _forkliftIdController.dispose();
    super.dispose();
  }

  void _submit() {
    final bay = _bayController.text.trim();
    final rack = _rackController.text.trim();
    if (bay.isEmpty) return;
    widget.onConfirm(bay, rack);
    Navigator.of(context).pop();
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
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: InventoryTheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  ),
                  child: const Icon(Icons.forklift, color: InventoryTheme.secondary, size: 20),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Move Bin / Relocate Rack', style: InventoryTheme.headlineSm()),
                    Text('Forklift Yard Navigation', style: InventoryTheme.labelSm()),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),

            // Item Name
            Text(
              widget.item.nameEn ?? widget.item.effectiveCode,
              style: InventoryTheme.bodyMd().copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                'Current Location: ${widget.item.location?.name ?? "UNASSIGNED"} · ${widget.item.rackShelf ?? "FLOOR STORAGE"}',
                style: InventoryTheme.labelSm(),
              ),
            ),
            const SizedBox(height: 16),

            // Target Bay Input
            Text('TARGET YARD BAY', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _bayController,
              style: InventoryTheme.bodyMd(),
              decoration: InputDecoration(
                hintText: 'e.g. BAY B-08, BAY C-01...',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Rack / Shelf Input
            Text('RACK / SHELF IDENTIFIER', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _rackController,
              style: InventoryTheme.bodyMd(),
              decoration: InputDecoration(
                hintText: 'e.g. RACK 04-B, SHELF 02, TIER 1...',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Forklift Operator ID
            Text('ASSIGNED FORKLIFT / OPERATOR', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _forkliftIdController,
              style: InventoryTheme.bodyMd(),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(InventoryTheme.roundEight)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('CANCEL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: InventoryTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(InventoryTheme.roundEight)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _submit,
                    child: Text('RELOCATE BIN', style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
