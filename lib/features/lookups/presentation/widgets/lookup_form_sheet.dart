import 'package:flutter/material.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/lookup_presets.dart';
import '../../data/models/lookup_item.dart';

class LookupFormSheet extends StatefulWidget {
  final LookupTable table;
  final LookupItem? existing;
  final String? initialName;
  final Future<void> Function(String name, String? unitOfMeasurement) onSubmit;

  const LookupFormSheet({
    super.key,
    required this.table,
    this.existing,
    this.initialName,
    required this.onSubmit,
  });

  static Future<bool?> show(
    BuildContext context, {
    required LookupTable table,
    LookupItem? existing,
    String? initialName,
    required Future<void> Function(String name, String? unitOfMeasurement) onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => LookupFormSheet(
        table: table,
        existing: existing,
        initialName: initialName,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<LookupFormSheet> createState() => _LookupFormSheetState();
}

class _LookupFormSheetState extends State<LookupFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _customUomController;

  String _selectedUom = 'meter';
  bool _useCustomUom = false;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existing?.name ?? widget.initialName ?? '',
    );
    final initialUom = widget.existing?.unitOfMeasurement?.trim();
    if (initialUom != null && initialUom.isNotEmpty) {
      final isPreset = kIsoUomPresets.any((p) => p.value == initialUom);
      if (isPreset) {
        _selectedUom = initialUom;
        _useCustomUom = false;
        _customUomController = TextEditingController();
      } else {
        _useCustomUom = true;
        _customUomController = TextEditingController(text: initialUom);
      }
    } else {
      _customUomController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customUomController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final uom = widget.table.hasUom
        ? (_useCustomUom ? _customUomController.text.trim() : _selectedUom)
        : null;

    setState(() => _isSaving = true);
    try {
      await widget.onSubmit(name, uom);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        setState(() => _error = apiErr.message);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.slate300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(widget.table.icon, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isEdit
                          ? 'Edit ${widget.table.singularTitle}'
                          : 'Add ${widget.table.singularTitle}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  if (widget.table.isColor)
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _nameController,
                      builder: (_, value, _) {
                        final swatchColor = deriveColorFromName(
                          value.text.isEmpty ? 'RAL 9016' : value.text,
                        );
                        return Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: swatchColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.slate300, width: 1.5),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _nameController,
                maxLength: 255,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: '${widget.table.singularTitle} Name',
                  hintText: 'Enter ${widget.table.singularTitle.toLowerCase()} name...',
                ),
                validator: (val) {
                  final text = (val ?? '').trim();
                  if (text.isEmpty) return 'Name is required';
                  if (text.length > 255) return 'Maximum 255 characters';
                  return null;
                },
              ),
              if (widget.table.isColor) ...[
                const SizedBox(height: 8),
                const Text(
                  'RAL & ARCHITECTURAL PRESETS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in kRalColorPresets)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _nameController.text = preset.name,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.canvasLight,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: preset.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.slate300),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                preset.name,
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (widget.table.hasUom) ...[
                const SizedBox(height: 12),
                const Text(
                  'UNIT OF MEASUREMENT (ISO 80000)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final preset in kIsoUomPresets)
                      ChoiceChip(
                        label: Text(preset.value),
                        selected: !_useCustomUom && _selectedUom == preset.value,
                        onSelected: (_) {
                          setState(() {
                            _useCustomUom = false;
                            _selectedUom = preset.value;
                          });
                        },
                      ),
                    ChoiceChip(
                      label: const Text('Custom...'),
                      selected: _useCustomUom,
                      onSelected: (_) => setState(() => _useCustomUom = true),
                    ),
                  ],
                ),
                if (_useCustomUom) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _customUomController,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Custom Unit of Measurement',
                      hintText: 'e.g., pack, sheet, box',
                    ),
                    validator: (val) {
                      if (!_useCustomUom) return null;
                      if ((val ?? '').trim().isEmpty) return 'Unit of measurement is required';
                      return null;
                    },
                  ),
                ],
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _handleSave,
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(isEdit ? 'Save Changes' : 'Create'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
