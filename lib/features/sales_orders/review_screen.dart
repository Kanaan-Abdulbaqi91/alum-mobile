import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/network/api_error.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/group_items.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/sales_order.dart';
import '../../data/repositories/sales_order_repository.dart';
import 'sales_orders_provider.dart';
import 'widgets/order_updated_banner.dart';

/// Live Sales Order QA Review screen mirroring Web ReviewPage.tsx.
/// Supports:
/// - Grouped items with per-group actual weight & ±3% variance
/// - Per-item verification checkboxes (`reviewedChecked`) + Check All/Uncheck All
/// - OrderUpdatedBanner for live edits
/// - Reject & Send Back (`review -> preparation`) with mandatory rejection reason
/// - Send to Painting House (`review -> painting`) when `isPainting && sentToPaintingAt == null`
/// - Approve & Complete (`review -> completed`, deducting stock) otherwise
/// - Optimistic locking (`expectedUpdatedAt`) with HTTP 409 auto-reload recovery
class ReviewScreen extends ConsumerStatefulWidget {
  final String orderId;
  const ReviewScreen({super.key, required this.orderId});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _reviewerNotesController = TextEditingController();
  final _rejectReasonController = TextEditingController();

  SalesOrder? _order;
  List<ItemGroupBucket<SalesOrderItem>> _groups = const [];
  final Map<String, bool> _reviewedItems = {};
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  @override
  void dispose() {
    _reviewerNotesController.dispose();
    _rejectReasonController.dispose();
    super.dispose();
  }

  Future<void> _loadOrder() async {
    if (widget.orderId.isEmpty) {
      setState(() {
        _isLoading = false;
        _error = 'Invalid sales order ID.';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final order =
          await ref.read(salesOrderRepositoryProvider).getOrder(widget.orderId);
      if (!mounted) return;
      _reviewedItems.clear();
      for (final item in order.items) {
        _reviewedItems[item.id] = item.reviewedChecked;
      }
      final groups = groupByItemGroup<SalesOrderItem>(
        order.items,
        ungroupedLabel: 'Ungrouped Items',
        getGroupInfo: (i) => ItemGroupInfo(
          id: i.groupId,
          name: i.effectiveGroupName,
        ),
      );
      setState(() {
        _order = order;
        _groups = groups;
        _isLoading = false;
      });
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (!mounted) return;
      setState(() {
        _error = apiErr.message;
        _isLoading = false;
      });
    }
  }

  int get _totalItems => _order?.items.length ?? 0;

  int get _verifiedCount =>
      _reviewedItems.values.where((checked) => checked).length;

  bool get _allItemsVerified =>
      _totalItems > 0 && _verifiedCount == _totalItems;

  double _groupEstimatedWeight(ItemGroupBucket<SalesOrderItem> bucket) {
    return bucket.items.fold<double>(0.0, (sum, i) => sum + i.estimatedWeight);
  }

  double _groupActualWeight(
    SalesOrder order,
    ItemGroupBucket<SalesOrderItem> bucket,
  ) {
    for (final gw in order.groupWeights) {
      if (gw.groupKey == bucket.key) return gw.actualWeight;
    }
    // Legacy fallback: sum item actual weights
    return bucket.items
        .fold<double>(0.0, (sum, i) => sum + (i.actualWeight ?? 0.0));
  }

  List<Map<String, dynamic>> _buildCheckedItemsPayload() {
    final items = _order?.items ?? const <SalesOrderItem>[];
    return items
        .map((item) => <String, dynamic>{
              'id': item.id,
              'checked': _reviewedItems[item.id] == true,
            })
        .toList();
  }

  void _toggleGroupCheckAll(ItemGroupBucket<SalesOrderItem> bucket) {
    final allChecked =
        bucket.items.every((item) => _reviewedItems[item.id] == true);
    setState(() {
      for (final item in bucket.items) {
        _reviewedItems[item.id] = !allChecked;
      }
    });
  }

  Future<void> _handleReject() async {
    final reason = _rejectReasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a rejection reason before sending the order back.',
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirm = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Reject & Send Back to Preparation?',
      message:
          'The preparer will be notified with your rejection reason to re-weigh and verify items.',
      confirmLabel: 'Reject Order',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.danger,
      icon: Icons.undo_rounded,
    );
    if (confirm?.confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(salesOrderRepositoryProvider).updateStatus(
            _order!.id,
            'preparation',
            rejectReason: reason,
            expectedUpdatedAt: _order!.updatedAt,
            checkedItems: _buildCheckedItemsPayload(),
            notes: _reviewerNotesController.text.trim().isNotEmpty
                ? _reviewerNotesController.text.trim()
                : null,
          );
      ref.invalidate(salesOrderDetailProvider(_order!.id));
      ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order rejected and returned to preparation.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(AppRoutes.salesOrdersList());
    } on OrderConflictException catch (conflict) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(conflict.message),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
      await _loadOrder();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handlePrimaryApprove(bool needsPainting) async {
    if (!_allItemsVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please verify all items ($_verifiedCount/$_totalItems verified) before approving.',
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final targetStatus = needsPainting ? 'painting' : 'completed';
    final confirm = await showGlobalConfirmationBottomSheet(
      context,
      title: needsPainting
          ? 'Send to Painting House?'
          : 'Approve & Complete Order?',
      message: needsPainting
          ? 'This order is flagged for coating. It will move to the Painting House queue.'
          : 'Approving will permanently deduct reserved stock quantities from inventory.',
      confirmLabel: needsPainting ? 'Send to Painting' : 'Approve & Complete',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.warning,
      icon: needsPainting
          ? Icons.format_paint_outlined
          : Icons.check_circle_outline_rounded,
    );
    if (confirm?.confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(salesOrderRepositoryProvider).updateStatus(
            _order!.id,
            targetStatus,
            expectedUpdatedAt: _order!.updatedAt,
            checkedItems: _buildCheckedItemsPayload(),
            notes: _reviewerNotesController.text.trim().isNotEmpty
                ? _reviewerNotesController.text.trim()
                : null,
          );
      ref.invalidate(salesOrderDetailProvider(_order!.id));
      ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            needsPainting
                ? 'Order sent to Painting House.'
                : 'Order approved and completed. Stock deducted.',
          ),
          backgroundColor: const Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(AppRoutes.salesOrdersList());
    } on OrderConflictException catch (conflict) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(conflict.message),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
      await _loadOrder();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('QA Review')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('QA Review')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.errorRed),
                const SizedBox(height: 12),
                Text(_error ?? 'Order not found.', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _loadOrder,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final order = _order!;
    final currentUser = ref.watch(authProvider).user;
    final needsPainting = order.isPainting && order.sentToPaintingAt == null;

    double totalEstimated = 0;
    double totalActual = 0;
    for (final g in _groups) {
      totalEstimated += _groupEstimatedWeight(g);
      totalActual += _groupActualWeight(order, g);
    }
    final overallVariance = totalEstimated > 0 && totalActual > 0
        ? ((totalActual - totalEstimated) / totalEstimated) * 100.0
        : null;
    final overallWithinTol =
        overallVariance == null || overallVariance.abs() <= 3.0;

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: Text(
          'Review #${order.orderNumber}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrder,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrder,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrderUpdatedBanner(
                order: order,
                currentUser: currentUser,
                onDismissed: _loadOrder,
              ),

              // Summary Card
              Card(
                elevation: 0,
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.customerName ?? 'Customer',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (order.isPainting) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.statusPaintingBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                needsPainting ? 'NEEDS PAINTING' : 'PAINTED',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.statusPaintingBorder,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Date: ${DateFormat('yyyy-MM-dd').format(order.date)} · Items: ${order.items.length}',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                      if (order.color != null && order.color!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Finish Color: ${order.color}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const Divider(height: 22),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            'Est. Weight: ${totalEstimated.toStringAsFixed(2)} kg',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Actual: ${totalActual.toStringAsFixed(2)} kg',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              if (overallVariance != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: overallWithinTol
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${overallVariance >= 0 ? '+' : ''}${overallVariance.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: overallWithinTol
                                          ? const Color(0xFF047857)
                                          : const Color(0xFFDC2626),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Verification Progress Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'QA Verification Checklist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineSm.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _allItemsVerified
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _allItemsVerified
                            ? const Color(0xFFA7F3D0)
                            : const Color(0xFFFCD34D),
                      ),
                    ),
                    child: Text(
                      '$_verifiedCount / $_totalItems Verified',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _allItemsVerified
                            ? const Color(0xFF047857)
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Grouped Items Cards
              for (final bucket in _groups) ...[
                _buildReviewGroupCard(order, bucket),
                const SizedBox(height: 12),
              ],

              const SizedBox(height: 4),
              TextFormField(
                controller: _reviewerNotesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reviewer Notes (optional)',
                  filled: true,
                  fillColor: AppColors.white,
                ),
              ),
              const SizedBox(height: 12),
              ExpansionTile(
                title: const Text(
                  'Need to Reject?',
                  style: TextStyle(
                    color: AppColors.statusCancelledBorder,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: AppColors.statusCancelledBg,
                collapsedBackgroundColor: AppColors.statusCancelledBg,
                childrenPadding: const EdgeInsets.all(14),
                children: [
                  TextFormField(
                    controller: _rejectReasonController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Rejection Reason (required to reject)',
                      filled: true,
                      fillColor: AppColors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          decoration: const BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!_allItemsVerified)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Verify all $_totalItems items before approving',
                    style: AppTypography.labelSm.copyWith(
                      color: const Color(0xFFB45309),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : _handleReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.statusCancelledBorder,
                        side: const BorderSide(
                          color: AppColors.statusCancelledBorder,
                        ),
                      ),
                      child: const Text(
                        'Reject',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: needsPainting
                            ? AppColors.statusPaintingBorder
                            : const Color(0xFF059669),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: (_isSubmitting || !_allItemsVerified)
                          ? null
                          : () => _handlePrimaryApprove(needsPainting),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              needsPainting
                                  ? 'Send to Painting House'
                                  : 'Approve & Complete',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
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

  Widget _buildReviewGroupCard(
    SalesOrder order,
    ItemGroupBucket<SalesOrderItem> bucket,
  ) {
    final checkedInGroup =
        bucket.items.where((i) => _reviewedItems[i.id] == true).length;
    final allInGroupChecked =
        bucket.items.isNotEmpty && checkedInGroup == bucket.items.length;
    final estWeight = _groupEstimatedWeight(bucket);
    final actualWeight = _groupActualWeight(order, bucket);
    final variance = estWeight > 0 && actualWeight > 0
        ? ((actualWeight - estWeight) / estWeight) * 100.0
        : null;
    final withinTol = variance == null || variance.abs() <= 3.0;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Group Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Icon(
                  bucket.isUngrouped
                      ? Icons.category_outlined
                      : Icons.folder_outlined,
                  size: 16,
                  color: AppColors.brandCobalt,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    bucket.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$checkedInGroup/${bucket.items.length}',
                  style: AppTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: allInGroupChecked
                        ? const Color(0xFF047857)
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _toggleGroupCheckAll(bucket),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: AppColors.brandCobalt,
                  ),
                  child: Text(
                    allInGroupChecked ? 'Uncheck All' : 'Check All',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.brandCobalt,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Items
          for (int i = 0; i < bucket.items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _buildReviewItemRow(bucket.items[i]),
          ],

          // Group Weight Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(13)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Group Est: ${estWeight.toStringAsFixed(2)} kg',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Actual: ${actualWeight.toStringAsFixed(2)} kg',
                      style: AppTypography.labelMd.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    if (variance != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: withinTol
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${variance >= 0 ? '+' : ''}${variance.toStringAsFixed(1)}%',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: withinTol
                                ? const Color(0xFF047857)
                                : const Color(0xFFDC2626),
                          ),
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

  Widget _buildReviewItemRow(SalesOrderItem item) {
    final checked = _reviewedItems[item.id] == true;
    return InkWell(
      onTap: () {
        setState(() {
          _reviewedItems[item.id] = !checked;
        });
      },
      child: Container(
        color: checked ? const Color(0xFFF0FDF4) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Checkbox(
              value: checked,
              activeColor: const Color(0xFF059669),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (val) {
                setState(() {
                  _reviewedItems[item.id] = val == true;
                });
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.item.nameEn.isNotEmpty
                        ? item.item.nameEn
                        : item.item.code,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.item.code.isNotEmpty ? '${item.item.code} · ' : ''}Qty: ${item.quantity.toStringAsFixed(0)} · Est: ${item.estimatedWeight.toStringAsFixed(2)} kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
