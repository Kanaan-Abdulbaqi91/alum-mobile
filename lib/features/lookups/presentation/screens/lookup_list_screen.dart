import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/auth/rbac.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/albar_page_layout.dart';
import '../../../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../../../core/widgets/permission_gate.dart';
import '../../data/lookup_presets.dart';
import '../../data/models/lookup_item.dart';
import '../providers/lookups_provider.dart';
import '../widgets/lookup_form_sheet.dart';

class LookupListScreen extends ConsumerStatefulWidget {
  final LookupTable table;

  const LookupListScreen({super.key, required this.table});

  @override
  ConsumerState<LookupListScreen> createState() => _LookupListScreenState();
}

class _LookupListScreenState extends ConsumerState<LookupListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    final ok = await LookupFormSheet.show(
      context,
      table: widget.table,
      onSubmit: (name, uom) async {
        await ref
            .read(lookupListProvider(widget.table).notifier)
            .createItem(name: name, unitOfMeasurement: uom);
      },
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.table.singularTitle} created successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openEdit(LookupItem item) async {
    final ok = await LookupFormSheet.show(
      context,
      table: widget.table,
      existing: item,
      onSubmit: (name, uom) async {
        await ref
            .read(lookupListProvider(widget.table).notifier)
            .updateItem(item.id, name: name, unitOfMeasurement: uom);
      },
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.table.singularTitle} updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDelete(LookupItem item) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Delete "${item.name}"?',
      message:
          'Records referencing this ${widget.table.singularTitle.toLowerCase()} may prevent deletion.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.danger,
      icon: Icons.delete_outline_rounded,
    );
    if (result?.confirmed != true || !mounted) return;

    try {
      await ref.read(lookupListProvider(widget.table).notifier).deleteItem(item.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${item.name}" deleted.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (!mounted) return;
      if (apiErr.isConflict) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Cannot Delete "${item.name}"'),
            content: Text(apiErr.message),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Understood'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rbac = ref.watch(rbacProvider);
    final itemsAsync = ref.watch(lookupListProvider(widget.table));
    final readableTables = LookupTable.values
        .where((t) => rbac.can('${t.permissionPrefix}:read'))
        .toList();

    return AlbarPageLayout(
      title: widget.table.title,
      moduleTag: 'MASTER DATA',
      scrollable: false,
      body: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: PermissionGate(
          permission: '${widget.table.permissionPrefix}:create',
          child: FloatingActionButton.extended(
            onPressed: _openCreate,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: Text('Add ${widget.table.singularTitle}'),
          ),
        ),
        body: Column(
          children: [
            // Horizontal 5-table switcher
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                itemCount: readableTables.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final t = readableTables[idx];
                  final selected = t == widget.table;
                  return ChoiceChip(
                    label: Text(t.title),
                    selected: selected,
                    onSelected: (_) {
                      if (!selected) {
                        context.pushReplacement(AppRoutes.lookupTable(t.apiSegment));
                      }
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search ${widget.table.title.toLowerCase()} by name...',
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: itemsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) {
                  final apiErr = AppApiException.fromError(err);
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cloud_off_outlined, size: 44, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          Text(apiErr.message, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () =>
                                ref.read(lookupListProvider(widget.table).notifier).refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                data: (items) {
                  final filtered = _searchQuery.isEmpty
                      ? items
                      : items.where((i) {
                          final matchName = i.name.toLowerCase().contains(_searchQuery);
                          final matchUom =
                              (i.unitOfMeasurement ?? '').toLowerCase().contains(_searchQuery);
                          return matchName || matchUom;
                        }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(widget.table.icon, size: 48, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No ${widget.table.title.toLowerCase()} match "$_searchQuery".'
                                  : 'No ${widget.table.title.toLowerCase()} yet.',
                              style: const TextStyle(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(lookupListProvider(widget.table).notifier).refresh(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final item = filtered[idx];
                        final code = deriveDisplayCode(widget.table, item.name, item.id);
                        final updatedStr = item.updatedAt != null
                            ? DateFormat('yyyy-MM-dd').format(item.updatedAt!)
                            : null;

                        return Card(
                          elevation: 0,
                          color: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            leading: widget.table.isColor
                                ? Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: deriveColorFromName(item.name, hexValue: item.hexValue),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.slate300, width: 1.2),
                                    ),
                                  )
                                : Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.canvasLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(widget.table.icon, color: AppColors.primary, size: 20),
                                  ),
                            title: Text(
                              item.name,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.canvasLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Text(
                                        code,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (widget.table.hasUom &&
                                      item.unitOfMeasurement != null &&
                                      item.unitOfMeasurement!.isNotEmpty)
                                    Container(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'UoM: ${item.unitOfMeasurement}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  if (updatedStr != null)
                                    Text(
                                      'Updated $updatedStr',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PermissionGate(
                                  permission: '${widget.table.permissionPrefix}:update',
                                  child: IconButton(
                                    tooltip: 'Edit',
                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                    onPressed: () => _openEdit(item),
                                  ),
                                ),
                                PermissionGate(
                                  permission: '${widget.table.permissionPrefix}:delete',
                                  child: IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 20,
                                      color: AppColors.statusCancelledBorder,
                                    ),
                                    onPressed: () => _confirmDelete(item),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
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
