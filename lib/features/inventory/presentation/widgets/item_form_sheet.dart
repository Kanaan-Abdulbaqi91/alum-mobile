import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/item_model.dart';
import '../../data/repositories/inventory_repository.dart';
import '../providers/inventory_filter_provider.dart';
import '../providers/inventory_provider.dart';

class ItemFormSheet extends ConsumerStatefulWidget {
  final ItemModel? item;
  const ItemFormSheet({super.key, this.item});

  @override
  ConsumerState<ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends ConsumerState<ItemFormSheet> {
  final _formKey = GlobalKey<FormState>();

  bool _isSaving = false;

  late TextEditingController _codeController;
  late TextEditingController _numberController;
  late TextEditingController _nameHeController;
  late TextEditingController _nameArController;
  late TextEditingController _quantityController;
  late TextEditingController _lowStockController;
  late TextEditingController _heightController;

  String? _systemId;
  String? _locationId;
  String? _colorId;
  String? _groupId;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _codeController = TextEditingController(text: item?.code);
    _numberController = TextEditingController(text: item?.number);
    _nameHeController = TextEditingController(text: item?.nameHe);
    _nameArController = TextEditingController(text: item?.nameAr);
    _quantityController = TextEditingController(text: item?.quantity.toString() ?? '0');
    _lowStockController = TextEditingController(text: item?.lowStockThreshold?.toString());
    _heightController = TextEditingController(text: item?.height?.toString());

    _systemId = item?.system?.id;
    _locationId = item?.location?.id;
    _colorId = item?.color?.id;
    _groupId = item?.group?.id;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _numberController.dispose();
    _nameHeController.dispose();
    _nameArController.dispose();
    _quantityController.dispose();
    _lowStockController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final isEdit = widget.item != null;
    final data = <String, dynamic>{
      'code': _codeController.text,
      'number': _numberController.text,
      'name_he': _nameHeController.text,
      'name_ar': _nameArController.text,
      if (!isEdit) 'quantity': int.tryParse(_quantityController.text) ?? 0,
      'low_stock_threshold': int.tryParse(_lowStockController.text),
      'height': double.tryParse(_heightController.text),
      'system_id': _systemId,
      'location_id': _locationId,
      'color_id': _colorId,
      'group_id': _groupId,
    };

    try {
      final repo = ref.read(inventoryRepositoryProvider);
      if (widget.item == null) {
        await repo.createItem(data);
      } else {
        await repo.updateItem(widget.item!.id, data);
      }
      ref.read(inventoryProvider.notifier).refresh();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(locationsProvider);
    final systemsAsync = ref.watch(systemsProvider);
    final colorsAsync = ref.watch(colorsProvider);
    final groupsAsync = ref.watch(groupsProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.item == null ? 'Add Item' : 'Edit Item', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _codeController,
                      decoration: const InputDecoration(labelText: 'Code', border: OutlineInputBorder(), isDense: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _numberController,
                      decoration: const InputDecoration(labelText: 'Number', border: OutlineInputBorder(), isDense: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameHeController,
                decoration: const InputDecoration(labelText: 'Name (Hebrew)', border: OutlineInputBorder(), isDense: true),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameArController,
                decoration: const InputDecoration(labelText: 'Name (Arabic)', border: OutlineInputBorder(), isDense: true),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      enabled: widget.item == null,
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        helperText: widget.item != null ? 'Use Adjust Qty' : null,
                        suffixIcon: widget.item != null ? const Icon(Icons.lock_outline, size: 16) : null,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (val) => widget.item == null && (val == null || val.isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _lowStockController,
                      decoration: const InputDecoration(labelText: 'Low Stock Threshold', border: OutlineInputBorder(), isDense: true),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      decoration: const InputDecoration(labelText: 'Height', border: OutlineInputBorder(), isDense: true),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _buildDropdown(
                label: 'Location',
                value: _locationId,
                items: locationsAsync.value?.map((l) => DropdownMenuItem(value: l.id, child: Text(l.name))).toList() ?? [],
                onChanged: (val) => setState(() => _locationId = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'System',
                value: _systemId,
                items: systemsAsync.value?.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList() ?? [],
                onChanged: (val) => setState(() => _systemId = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Color',
                value: _colorId,
                items: colorsAsync.value?.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList() ?? [],
                onChanged: (val) => setState(() => _colorId = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Group',
                value: _groupId,
                items: groupsAsync.value?.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))).toList() ?? [],
                onChanged: (val) => setState(() => _groupId = val),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
      items: [
        const DropdownMenuItem<String>(value: null, child: Text('None')),
        ...items,
      ],
      onChanged: onChanged,
    );
  }
}
