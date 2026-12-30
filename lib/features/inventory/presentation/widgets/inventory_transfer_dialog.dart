import 'package:flutter/material.dart';
import '../../data/models/item_model.dart';
import '../../theme/inventory_theme.dart';

class InventoryTransferDialog extends StatefulWidget {
  final ItemModel item;
  final void Function(String targetLocation, double transferQty, String notes) onConfirm;

  const InventoryTransferDialog({
    super.key,
    required this.item,
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required ItemModel item,
    required void Function(String targetLocation, double transferQty, String notes) onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (_) => InventoryTransferDialog(item: item, onConfirm: onConfirm),
    );
  }

  @override
  State<InventoryTransferDialog> createState() => _InventoryTransferDialogState();
}

class _InventoryTransferDialogState extends State<InventoryTransferDialog> {
  late TextEditingController _qtyController;
  late TextEditingController _notesController;
  String _selectedDestination = 'BAY B-01 (Extrusion Staging)';

  final List<String> _destinations = [
    'BAY B-01 (Extrusion Staging)',
    'BAY C-04 (Assembly Bay)',
    'BAY D-01 (Powder Coating Yard)',
    'PLANT 02 (Dammam Industrial)',
    'LINE 2 (Extrusion Feed Line)',
    'ANODIZING PLANT (Line 1)',
  ];

  @override
  void initState() {
    super.initState();
    final defaultQty = widget.item.quantity > 50 ? 50.0 : widget.item.quantity;
    _qtyController = TextEditingController(text: defaultQty.toInt().toString());
    _notesController = TextEditingController(text: 'Routine yard dispatch to production line');
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addQuantity(double delta) {
    final current = double.tryParse(_qtyController.text) ?? 0.0;
    final next = (current + delta).clamp(1.0, widget.item.quantity);
    _qtyController.text = next.toInt().toString();
  }

  void _setMax() {
    _qtyController.text = widget.item.quantity.toInt().toString();
  }

  void _submit() {
    final qty = double.tryParse(_qtyController.text) ?? 0.0;
    if (qty <= 0) return;
    widget.onConfirm(_selectedDestination, qty, _notesController.text.trim());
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
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: InventoryTheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      ),
                      child: const Icon(Icons.move_up_rounded, color: InventoryTheme.secondary, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quick Stock Transfer', style: InventoryTheme.headlineSm()),
                        Text('Yard & Plant Movement', style: InventoryTheme.labelSm()),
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

            // Item Context Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: InventoryTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.nameEn ?? widget.item.effectiveCode,
                          style: InventoryTheme.bodyMd().copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            'Current: ${widget.item.location?.name ?? "BAY A-12"} · Available: ${widget.item.formattedQuantity} ${widget.item.unitOfMeasure}',
                            style: InventoryTheme.labelSm(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Destination Bay Dropdown
            Text('DESTINATION YARD / BAY', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: InventoryTheme.outlineVariant),
                borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _selectedDestination,
                  items: _destinations
                      .map((d) => DropdownMenuItem(value: d, child: Text(d, style: InventoryTheme.bodyMd())))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDestination = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Transfer Quantity with quick presets
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'TRANSFER QUANTITY (${widget.item.unitOfMeasure})',
                    style: InventoryTheme.labelSm(weight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: _setMax,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text('MAX AVAILABLE', style: InventoryTheme.labelSm(color: InventoryTheme.secondary, weight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: InventoryTheme.monoQuantity(color: InventoryTheme.primarySlate),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
                suffixText: widget.item.unitOfMeasure,
                suffixStyle: InventoryTheme.labelSm(weight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),

            // Quick increment chips
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('+10'),
                  labelStyle: InventoryTheme.labelSm(weight: FontWeight.w700),
                  onPressed: () => _addQuantity(10),
                ),
                ActionChip(
                  label: const Text('+50'),
                  labelStyle: InventoryTheme.labelSm(weight: FontWeight.w700),
                  onPressed: () => _addQuantity(50),
                ),
                ActionChip(
                  label: const Text('+100'),
                  labelStyle: InventoryTheme.labelSm(weight: FontWeight.w700),
                  onPressed: () => _addQuantity(100),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Transfer Reason / Notes
            Text('OPERATIONAL NOTES / WORK ORDER', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              style: InventoryTheme.bodyMd(),
              decoration: InputDecoration(
                hintText: 'Enter dispatch reason or shift order...',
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
                    child: Text('CONFIRM TRANSFER', style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700)),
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
