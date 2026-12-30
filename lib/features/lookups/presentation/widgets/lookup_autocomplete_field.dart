import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/rbac.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/repositories/lookup_repository.dart';
import '../../data/lookup_presets.dart';
import '../../data/models/lookup_item.dart';
import '../providers/lookups_provider.dart';
import 'lookup_form_sheet.dart';

/// Reusable mobile-first lookup picker with debounced server search and RBAC-gated
/// inline "+ Create New" matching Web's LookupAutocomplete.tsx.
class LookupAutocompleteField extends ConsumerWidget {
  final LookupTable table;
  final String label;
  final String? selectedId;
  final String? selectedName;
  final String? selectedUom;
  final bool enabled;
  final String? placeholder;
  final ValueChanged<LookupItem?> onChanged;

  const LookupAutocompleteField({
    super.key,
    required this.table,
    required this.label,
    required this.onChanged,
    this.selectedId,
    this.selectedName,
    this.selectedUom,
    this.enabled = true,
    this.placeholder,
  });

  Future<void> _openPicker(BuildContext context, WidgetRef ref) async {
    if (!enabled) return;
    final picked = await showModalBottomSheet<LookupItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LookupSearchSheet(table: table),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSelection = selectedId != null && selectedId!.isNotEmpty && (selectedName ?? '').isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? () => _openPicker(context, ref) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: enabled ? AppColors.white : AppColors.canvasLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                if (hasSelection && table.isColor) ...[
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: deriveColorFromName(selectedName!),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.slate300),
                    ),
                  ),
                  const SizedBox(width: 10),
                ] else ...[
                  Icon(table.icon, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    hasSelection
                        ? (selectedUom != null && selectedUom!.isNotEmpty
                            ? '$selectedName ($selectedUom)'
                            : selectedName!)
                        : (placeholder ?? 'Select ${table.singularTitle.toLowerCase()}...'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: hasSelection ? FontWeight.w600 : FontWeight.normal,
                      color: hasSelection ? AppColors.text : AppColors.textMuted,
                    ),
                  ),
                ),
                if (hasSelection && enabled)
                  GestureDetector(
                    onTap: () => onChanged(null),
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted),
                    ),
                  )
                else
                  const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LookupSearchSheet extends ConsumerStatefulWidget {
  final LookupTable table;
  const _LookupSearchSheet({required this.table});

  @override
  ConsumerState<_LookupSearchSheet> createState() => _LookupSearchSheetState();
}

class _LookupSearchSheetState extends ConsumerState<_LookupSearchSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<LookupItem> _results = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(lookupRepositoryProvider);
      final items = query.trim().isEmpty
          ? await repo.list(widget.table)
          : await repo.search(widget.table, query);
      if (mounted) {
        setState(() {
          _results = items;
          _loading = false;
        });
      }
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        setState(() {
          _error = apiErr.message;
          _loading = false;
        });
      }
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _fetch(value));
  }

  Future<void> _openInlineCreate() async {
    final typed = _searchController.text.trim();
    LookupItem? created;
    final ok = await LookupFormSheet.show(
      context,
      table: widget.table,
      initialName: typed.isNotEmpty ? typed : null,
      onSubmit: (name, uom) async {
        created = await ref
            .read(lookupListProvider(widget.table).notifier)
            .createItem(name: name, unitOfMeasurement: uom);
      },
    );
    if (ok == true && created != null && mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCreate = ref.watch(canPermissionProvider('${widget.table.permissionPrefix}:create'));
    final query = _searchController.text.trim();
    final hasExactMatch = query.isNotEmpty &&
        _results.any((item) => item.name.toLowerCase() == query.toLowerCase());

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).viewInsets.bottom + 12),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(widget.table.icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Select ${widget.table.singularTitle}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
                if (canCreate)
                  TextButton.icon(
                    onPressed: _openInlineCreate,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search ${widget.table.title.toLowerCase()}...',
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _fetch('');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            if (canCreate && query.isNotEmpty && !hasExactMatch && !_loading)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppColors.primary),
                ),
                leading: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                title: Text(
                  'Create "$query"',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
                onTap: _openInlineCreate,
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_error!, textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: () => _fetch(_searchController.text),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : _results.isEmpty
                          ? Center(
                              child: Text(
                                'No ${widget.table.title.toLowerCase()} found.',
                                style: const TextStyle(color: AppColors.textMuted),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _results.length,
                              separatorBuilder: (_, _) => const Divider(height: 1),
                              itemBuilder: (_, idx) {
                                final item = _results[idx];
                                return ListTile(
                                  leading: widget.table.isColor
                                      ? Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: deriveColorFromName(item.name, hexValue: item.hexValue),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: AppColors.slate300),
                                          ),
                                        )
                                      : Icon(widget.table.icon, color: AppColors.textMuted, size: 20),
                                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: item.unitOfMeasurement != null && item.unitOfMeasurement!.isNotEmpty
                                      ? Text('UoM: ${item.unitOfMeasurement}')
                                      : null,
                                  onTap: () => Navigator.of(context).pop(item),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
