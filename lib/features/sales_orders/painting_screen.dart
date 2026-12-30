import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_error.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/group_items.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/sales_order.dart';
import '../../data/repositories/sales_order_repository.dart';

/// Live Sales Order Painting House screen mirroring Web PaintingPage.tsx.
/// Marks an order returned from coating (`painting -> review`).
class PaintingScreen extends ConsumerStatefulWidget {
  final String orderId;
  const PaintingScreen({super.key, required this.orderId});

  @override
  ConsumerState<PaintingScreen> createState() => _PaintingScreenState();
}

class _PaintingScreenState extends ConsumerState<PaintingScreen> {
  final _notesController = TextEditingController();
  SalesOrder? _order;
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
    _notesController.dispose();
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
      setState(() {
        _order = order;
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

  Future<void> _handleMarkReturned() async {
    final confirm = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Mark Returned from Painting?',
      message:
          'This will notify QA reviewers that coated profiles are back for final approval.',
      confirmLabel: 'Mark Returned',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.warning,
      icon: Icons.check_circle_outline_rounded,
    );
    if (confirm?.confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(salesOrderRepositoryProvider).updateStatus(
            _order!.id,
            'review',
            expectedUpdatedAt: _order!.updatedAt,
            notes: _notesController.text.trim().isNotEmpty
                ? _notesController.text.trim()
                : 'Returned from painting house',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Order returned from painting and queued for final QA review.',
          ),
          backgroundColor: Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(AppRoutes.salesOrdersList());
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
        appBar: AppBar(title: const Text('Painting House')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Painting House')),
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
    final groups = groupByItemGroup<SalesOrderItem>(
      order.items,
      ungroupedLabel: 'Ungrouped Items',
      getGroupInfo: (i) => ItemGroupInfo(
        id: i.groupId,
        name: i.effectiveGroupName,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      appBar: AppBar(
        title: Text(
          'Painting #${order.orderNumber}',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              color: AppColors.statusPaintingBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.statusPaintingBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.format_paint,
                          color: AppColors.statusPaintingBorder,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Order #${order.orderNumber}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.statusPaintingBorder,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Customer: ${order.customerName ?? 'Customer'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Coating Color: ${order.color ?? 'Standard Finish'}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                    if (order.sentToPaintingAt != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Sent: ${DateFormat('yyyy-MM-dd HH:mm').format(order.sentToPaintingAt!)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Items for Painting (${order.items.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final bucket in groups) ...[
              Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                color: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.recessedContainerLow,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(13),
                        ),
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            bucket.isUngrouped
                                ? Icons.category_outlined
                                : Icons.folder_outlined,
                            size: 15,
                            color: AppColors.statusPaintingBorder,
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
                            '${bucket.items.length} ${bucket.items.length == 1 ? 'item' : 'items'}',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (int i = 0; i < bucket.items.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        title: Text(
                          bucket.items[i].item.nameEn.isNotEmpty
                              ? bucket.items[i].item.nameEn
                              : bucket.items[i].item.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          bucket.items[i].item.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          'Qty: ${bucket.items[i].quantity.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Return / Coating Inspection Notes (optional)',
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusPaintingBorder,
              foregroundColor: Colors.white,
            ),
            onPressed: _isSubmitting ? null : _handleMarkReturned,
            child: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Mark Returned to QA Review'),
          ),
        ),
      ),
    );
  }
}
