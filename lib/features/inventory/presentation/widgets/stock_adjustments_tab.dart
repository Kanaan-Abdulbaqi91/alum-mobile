import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/auth/rbac.dart';
import '../../../../data/models/user.dart';
import '../../data/models/quantity_adjustment_model.dart';
import '../../theme/inventory_theme.dart';
import '../providers/quantity_adjustments_provider.dart';

/// Manager Approval & Audit History tab mirroring Web's `StockAdjustmentsTab.tsx`.
class StockAdjustmentsTab extends ConsumerStatefulWidget {
  final ValueChanged<String>? onToast;

  const StockAdjustmentsTab({super.key, this.onToast});

  @override
  ConsumerState<StockAdjustmentsTab> createState() => _StockAdjustmentsTabState();
}

class _StockAdjustmentsTabState extends ConsumerState<StockAdjustmentsTab> {
  final _searchController = TextEditingController();

  static const _statusFilters = [
    ('all', 'All'),
    ('pending', 'Pending'),
    ('approved', 'Approved'),
    ('rejected', 'Rejected'),
    ('cancelled', 'Cancelled'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    if (widget.onToast != null) {
      widget.onToast!(msg);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _handleApprove(QuantityAdjustmentRecord adj) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(adj.isStale ? 'Stale Stock Warning' : 'Approve Stock Adjustment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (adj.isStale) ...[
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  'Stock changed since this request was submitted '
                  '(was ${adj.quantityBeforeRequest}, now ${adj.item?.currentQuantity ?? '?'}). '
                  'Approving will apply ${adj.adjustmentType == 'delta' ? 'delta ${adj.signedDelta}' : 'exact qty ${adj.requestedQuantity}'}.',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF92400E)),
                ),
              ),
            ],
            Text(
              'Approve adjustment for ${adj.item?.localizedName('en') ?? adj.itemId} '
              '(${adj.quantityBeforeRequest} → ${adj.requestedQuantity}, ${adj.signedDelta})?',
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(adj.isStale ? 'Confirm Stale Approval' : 'Approve'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref.read(quantityAdjustmentsProvider.notifier).approve(
            adj.id,
            confirmStale: adj.isStale,
          );
      _toast('Adjustment approved and stock updated.');
    } on StaleStockException catch (stale) {
      if (!mounted) return;
      final retry = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Stock Changed Since Request'),
          content: Text(
            'Current live stock is ${stale.currentQuantity} (was ${stale.quantityBeforeRequest} when requested). '
            'Confirm approval to apply this adjustment against the current stock?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD97706),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm & Apply'),
            ),
          ],
        ),
      );
      if (retry == true) {
        try {
          await ref.read(quantityAdjustmentsProvider.notifier).approve(
                adj.id,
                confirmStale: true,
              );
          _toast('Adjustment approved and stock updated.');
        } catch (e) {
          _toast('Approval failed: $e');
        }
      }
    } catch (e) {
      _toast('Approval failed: $e');
    }
  }

  Future<void> _handleReject(QuantityAdjustmentRecord adj) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Adjustment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Provide a reason for rejecting ${adj.item?.localizedName('en') ?? adj.itemId}:'),
            const SizedBox(height: 10),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Rejection reason (required)...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: InventoryTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final text = reasonController.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx, text);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    reasonController.dispose();
    if (reason == null || reason.isEmpty) return;

    try {
      await ref.read(quantityAdjustmentsProvider.notifier).reject(
            adj.id,
            rejectionReason: reason,
          );
      _toast('Adjustment request rejected.');
    } catch (e) {
      _toast('Reject failed: $e');
    }
  }

  Future<void> _handleCancel(QuantityAdjustmentRecord adj) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Adjustment Request'),
        content: const Text('Are you sure you want to cancel this pending stock adjustment request?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: InventoryTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref.read(quantityAdjustmentsProvider.notifier).cancel(adj.id);
      _toast('Adjustment request cancelled.');
    } catch (e) {
      _toast('Cancel failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quantityAdjustmentsProvider);
    final rbac = ref.watch(rbacProvider);
    final user = ref.watch(authProvider).user;
    final canApprove = rbac.can('inventory:approve');
    final canUpdate = rbac.can('inventory:update');
    final isAdmin = user?.role == UserRole.admin || user?.role == UserRole.superAdmin;
    final lang = Localizations.localeOf(context).languageCode;

    return RefreshIndicator(
      color: InventoryTheme.secondary,
      onRefresh: () => ref.read(quantityAdjustmentsProvider.notifier).fetch(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Search input
          TextField(
            controller: _searchController,
            onChanged: (v) => ref.read(quantityAdjustmentsProvider.notifier).setSearchQuery(v),
            decoration: InputDecoration(
              hintText: 'Search by item, code, notes, requester...',
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(quantityAdjustmentsProvider.notifier).setSearchQuery('');
                      },
                    )
                  : null,
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: InventoryTheme.outlineVariant),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Status filter pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((entry) {
                final (code, label) = entry;
                final selected = state.statusFilter == code;
                final badge = code == 'pending' && state.pendingCount > 0 ? ' (${state.pendingCount})' : '';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$label$badge'),
                    selected: selected,
                    onSelected: (_) =>
                        ref.read(quantityAdjustmentsProvider.notifier).setStatusFilter(code),
                    selectedColor: InventoryTheme.primary,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : InventoryTheme.primarySlate,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          if (state.isLoading && state.adjustments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.error != null && state.adjustments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    Text(state.error!, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => ref.read(quantityAdjustmentsProvider.notifier).fetch(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (state.adjustments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'No stock adjustment requests found.',
                  style: InventoryTheme.bodyMd(color: const Color(0xFF64748B)),
                ),
              ),
            )
          else ...[
            for (final adj in state.adjustments)
              _AdjustmentCard(
                record: adj,
                lang: lang,
                canApprove: canApprove && adj.isPending && !state.isMutating,
                canCancel: canUpdate &&
                    adj.isPending &&
                    !state.isMutating &&
                    (adj.requestedBy == user?.id || isAdmin),
                onApprove: () => _handleApprove(adj),
                onReject: () => _handleReject(adj),
                onCancel: () => _handleCancel(adj),
              ),

            if (state.totalPages > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: state.page > 1
                          ? () => ref
                              .read(quantityAdjustmentsProvider.notifier)
                              .fetch(page: state.page - 1)
                          : null,
                      child: const Text('Previous'),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Page ${state.page} / ${state.totalPages}',
                      style: InventoryTheme.labelSm(weight: FontWeight.w700),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: state.page < state.totalPages
                          ? () => ref
                              .read(quantityAdjustmentsProvider.notifier)
                              .fetch(page: state.page + 1)
                          : null,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _AdjustmentCard extends StatelessWidget {
  final QuantityAdjustmentRecord record;
  final String lang;
  final bool canApprove;
  final bool canCancel;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onCancel;

  const _AdjustmentCard({
    required this.record,
    required this.lang,
    required this.canApprove,
    required this.canCancel,
    required this.onApprove,
    required this.onReject,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final itemName = record.item?.localizedName(lang) ?? record.itemId;
    final itemCode = record.item?.code;
    final dateText = DateFormat('yyyy-MM-dd HH:mm').format(record.createdAt.toLocal());

    Color statusBg;
    Color statusFg;
    switch (record.status) {
      case 'approved':
        statusBg = const Color(0xFFDCFCE7);
        statusFg = const Color(0xFF15803D);
        break;
      case 'rejected':
        statusBg = const Color(0xFFFEE2E2);
        statusFg = const Color(0xFFB91C1C);
        break;
      case 'cancelled':
        statusBg = const Color(0xFFF1F5F9);
        statusFg = const Color(0xFF475569);
        break;
      case 'pending':
      default:
        statusBg = const Color(0xFFFEF3C7);
        statusFg = const Color(0xFFB45309);
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: record.isStale ? const Color(0xFFF59E0B) : InventoryTheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Item name + status pill
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemName,
                      style: InventoryTheme.headlineSm(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (itemCode != null && itemCode.isNotEmpty)
                      Text(
                        itemCode,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  record.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Qty transition + delta + reason category
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: InventoryTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    record.isApproved && record.quantityAfterApproval != null
                        ? '${record.quantityBeforeApproval ?? record.quantityBeforeRequest} → ${record.quantityAfterApproval}'
                        : '${record.quantityBeforeRequest} → ${record.requestedQuantity}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: InventoryTheme.primarySlate,
                    ),
                  ),
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: record.delta >= 0
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    record.signedDelta,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: record.delta >= 0
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  adjustmentReasonLabel(record.reasonCategory),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D4ED8),
                  ),
                ),
              ),
            ],
          ),

          if (record.isStale) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 15, color: Color(0xFFB45309)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Stock changed since request (now ${record.item?.currentQuantity ?? '?'})',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),
          Text(
            record.notes,
            style: InventoryTheme.bodySm(color: const Color(0xFF334155)),
          ),

          if (record.rejectionReason != null && record.rejectionReason!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Rejection: ${record.rejectionReason}',
              style: InventoryTheme.bodySm(color: InventoryTheme.error),
            ),
          ],

          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                'By ${record.requestedByName} · $dateText',
                style: InventoryTheme.labelSm(color: const Color(0xFF64748B)),
              ),
              if (record.reviewedByName != null)
                Text(
                  'Reviewed by ${record.reviewedByName}',
                  style: InventoryTheme.labelSm(color: const Color(0xFF64748B)),
                ),
            ],
          ),

          if (canApprove || canCancel) ...[
            const Divider(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                if (canCancel)
                  OutlinedButton(
                    onPressed: onCancel,
                    child: const Text('Cancel Request'),
                  ),
                if (canApprove) ...[
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: InventoryTheme.error),
                    onPressed: onReject,
                    child: const Text('Reject'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    onPressed: onApprove,
                    child: const Text('Approve'),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
