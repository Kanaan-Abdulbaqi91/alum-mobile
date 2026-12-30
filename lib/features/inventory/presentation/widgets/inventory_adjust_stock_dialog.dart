import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/item_model.dart';
import '../../data/models/quantity_adjustment_model.dart';
import '../../theme/inventory_theme.dart';

class QuantityAdjustmentSubmitData {
  final String adjustmentType; // 'delta' | 'set_exact'
  final int value;
  final String reasonCategory;
  final String notes;

  const QuantityAdjustmentSubmitData({
    required this.adjustmentType,
    required this.value,
    required this.reasonCategory,
    required this.notes,
  });
}

/// Manager-approved Quantity Adjustment dialog mirroring Web's `QuantityAdjustmentDialog.tsx`.
class InventoryAdjustStockDialog extends StatefulWidget {
  final ItemModel item;
  final Future<void> Function(QuantityAdjustmentSubmitData data) onSubmit;

  const InventoryAdjustStockDialog({
    super.key,
    required this.item,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required ItemModel item,
    required Future<void> Function(QuantityAdjustmentSubmitData data) onSubmit,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => InventoryAdjustStockDialog(item: item, onSubmit: onSubmit),
    );
  }

  @override
  State<InventoryAdjustStockDialog> createState() => _InventoryAdjustStockDialogState();
}

class _InventoryAdjustStockDialogState extends State<InventoryAdjustStockDialog> {
  String _adjustmentType = 'delta'; // 'delta' | 'set_exact'
  late final TextEditingController _valueController;
  late final TextEditingController _notesController;
  String _reasonCategory = kAdjustmentReasonCategories.first;
  bool _isSubmitting = false;
  String? _error;

  int get _currentQty => widget.item.quantity.round();

  int? get _parsedValue => int.tryParse(_valueController.text.trim());

  int? get _resultingQty {
    final v = _parsedValue;
    if (v == null) return null;
    return _adjustmentType == 'delta' ? _currentQty + v : v;
  }

  int? get _computedDelta {
    final result = _resultingQty;
    if (result == null) return null;
    return result - _currentQty;
  }

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _valueController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _setMode(String mode) {
    if (_adjustmentType == mode) return;
    setState(() {
      _adjustmentType = mode;
      _valueController.text = mode == 'set_exact' ? '$_currentQty' : '';
      _error = null;
    });
  }

  Future<void> _handleSubmit() async {
    final v = _parsedValue;
    final res = _resultingQty;
    final delta = _computedDelta;
    final notes = _notesController.text.trim();

    if (v == null) {
      setState(() => _error = 'Enter a valid whole number.');
      return;
    }
    if (delta == null || delta == 0) {
      setState(() => _error = 'Adjustment must result in a non-zero quantity change.');
      return;
    }
    if (res == null || res < 0) {
      setState(() => _error = 'Resulting quantity cannot be negative.');
      return;
    }
    if (notes.isEmpty) {
      setState(() => _error = 'Audit notes are required for manager review.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await widget.onSubmit(
        QuantityAdjustmentSubmitData(
          adjustmentType: _adjustmentType,
          value: v,
          reasonCategory: _reasonCategory,
          notes: notes,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = _resultingQty;
    final delta = _computedDelta;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InventoryTheme.roundTwelve),
      ),
      backgroundColor: InventoryTheme.surfaceContainerLowest,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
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
                  child: const Icon(Icons.tune_rounded, color: InventoryTheme.secondary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Request Stock Adjustment',
                        style: InventoryTheme.headlineSm(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.item.nameEn ?? widget.item.effectiveCode,
                        style: InventoryTheme.labelSm(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Approval notice banner
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFFB45309)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This change will NOT update stock levels until approved by a manager.',
                      style: InventoryTheme.bodySm(color: const Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Mode toggle
            Row(
              children: [
                Expanded(
                  child: _ModeChip(
                    label: 'Add / Remove (+/-)',
                    selected: _adjustmentType == 'delta',
                    onTap: () => _setMode('delta'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ModeChip(
                    label: 'Set Exact Count',
                    selected: _adjustmentType == 'set_exact',
                    onTap: () => _setMode('set_exact'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Value input
            Text(
              _adjustmentType == 'delta'
                  ? 'QUANTITY CHANGE (e.g. +10 or -5)'
                  : 'TARGET EXACT STOCK (${widget.item.unitOfMeasure})',
              style: InventoryTheme.labelSm(weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _valueController,
              onChanged: (_) => setState(() => _error = null),
              keyboardType: TextInputType.numberWithOptions(
                signed: _adjustmentType == 'delta',
                decimal: false,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  _adjustmentType == 'delta' ? RegExp(r'^-?\d*') : RegExp(r'^\d*'),
                ),
              ],
              style: InventoryTheme.monoQuantity(color: InventoryTheme.primarySlate),
              decoration: InputDecoration(
                hintText: _adjustmentType == 'delta' ? 'e.g. -5 or 12' : '$_currentQty',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Live Before -> After Preview
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: InventoryTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: InventoryTheme.outlineVariant),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$_currentQty → ${res ?? '?'} ${widget.item.unitOfMeasure}',
                      style: InventoryTheme.labelSm(
                        color: (res != null && res < 0)
                            ? InventoryTheme.error
                            : InventoryTheme.primarySlate,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (delta != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: delta > 0
                            ? const Color(0xFFDCFCE7)
                            : delta < 0
                                ? const Color(0xFFFEE2E2)
                                : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          delta > 0 ? '+$delta' : '$delta',
                          style: InventoryTheme.labelSm(
                            color: delta > 0
                                ? const Color(0xFF15803D)
                                : delta < 0
                                    ? const Color(0xFFB91C1C)
                                    : const Color(0xFF475569),
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Reason Category Dropdown
            Text('REASON CATEGORY *', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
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
                  value: _reasonCategory,
                  items: kAdjustmentReasonCategories
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(adjustmentReasonLabel(c), style: InventoryTheme.bodyMd()),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _reasonCategory = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Required Audit Notes
            Text('AUDIT NOTES *', style: InventoryTheme.labelSm(weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              maxLines: 3,
              onChanged: (_) => setState(() => _error = null),
              style: InventoryTheme.bodyMd(),
              decoration: InputDecoration(
                hintText: 'Explain why stock is being adjusted (required for manager review)...',
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                  borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: InventoryTheme.bodySm(color: InventoryTheme.error),
              ),
            ],
            const SizedBox(height: 18),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                    child: const Text('CANCEL'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: InventoryTheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(InventoryTheme.roundEight),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _isSubmitting ? null : _handleSubmit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            'SUBMIT REQUEST',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700),
                          ),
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

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? InventoryTheme.primary : InventoryTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? InventoryTheme.primary : InventoryTheme.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: InventoryTheme.labelSm(
            color: selected ? Colors.white : InventoryTheme.primarySlate,
            weight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
