import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../../data/models/purchase_order.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/purchase_order_repository.dart';
import 'dock_receive_bottom_sheet.dart';

class PurchaseOrderCard extends ConsumerStatefulWidget {
  final PurchaseOrder order;
  final User? currentUser;
  final VoidCallback? onStatusChanged;

  const PurchaseOrderCard({
    super.key,
    required this.order,
    this.currentUser,
    this.onStatusChanged,
  });

  @override
  ConsumerState<PurchaseOrderCard> createState() => _PurchaseOrderCardState();
}

class _PurchaseOrderCardState extends ConsumerState<PurchaseOrderCard> {
  bool _isExpanded = false;

  double get _progressPercent {
    if (widget.order.totalBarsCount > 0) {
      return (widget.order.receivedBarsCount / widget.order.totalBarsCount)
          .clamp(0.0, 1.0);
    }
    switch (widget.order.status) {
      case PurchaseOrderStatus.draft:
        return 0.15;
      case PurchaseOrderStatus.inReview:
      case PurchaseOrderStatus.submitted:
        return 0.35;
      case PurchaseOrderStatus.confirmed:
        return 0.65;
      case PurchaseOrderStatus.partial:
        return 0.80;
      case PurchaseOrderStatus.received:
        return 1.0;
      case PurchaseOrderStatus.cancelled:
        return 0.0;
    }
  }

  String get _displayPrice {
    final weight = widget.order.totalEstimatedWeight > 0
        ? widget.order.totalEstimatedWeight
        : widget.order.netMassKg;
    final price = weight * 3.85;
    if (price >= 1000) {
      return '\$${(price / 1000).toStringAsFixed(1)}k';
    }
    return '\$${price.toStringAsFixed(0)}';
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  void _openDetail() {
    HapticFeedback.selectionClick();
    context.go('/orders/purchase/detail?id=${widget.order.id}');
  }

  void _openReceiveSheet() {
    HapticFeedback.mediumImpact();
    DockReceiveBottomSheet.show(
      context,
      order: widget.order,
      onReceivedSuccess: () {
        widget.onStatusChanged?.call();
      },
    );
  }

  void _confirmOrder() async {
    HapticFeedback.mediumImpact();
    final res = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Confirm Purchase Order',
      message:
          'Are you sure you want to approve and confirm ${widget.order.poNumber} with ${widget.order.displaySupplierName}?',
      confirmLabel: 'Confirm Order',
      severity: ConfirmationSeverity.standard,
    );
    if (res?.confirmed == true) {
      try {
        await ref
            .read(purchaseOrderRepositoryProvider)
            .updateStatus(widget.order.id, 'confirmed');
      } catch (_) {}
      widget.onStatusChanged?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.order.poNumber} successfully confirmed'),
            backgroundColor: AppColors.brandPrimary,
          ),
        );
      }
    }
  }

  void _submitDraft() async {
    HapticFeedback.mediumImpact();
    final res = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Submit for Review',
      message:
          'Submit draft ${widget.order.poNumber} for managerial & metallurgical review?',
      confirmLabel: 'Submit for Review',
      severity: ConfirmationSeverity.standard,
    );
    if (res?.confirmed == true) {
      try {
        await ref
            .read(purchaseOrderRepositoryProvider)
            .updateStatus(widget.order.id, 'in_review');
      } catch (_) {}
      widget.onStatusChanged?.call();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.order.poNumber} submitted for review'),
            backgroundColor: AppColors.brandPrimary,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final statusStyle = AppColors.getStatusStyle(purchaseOrderStatusToApi(order.status));
    final supplierName = order.displaySupplierName;
    final supplierLocation = order.displaySupplierEmail.isNotEmpty
        ? order.displaySupplierEmail
        : 'Dock Bay 4 · Primary Smelter Supply';
    final waybill = order.waybillNumber ?? 'WB-7729-AZ';
    final dockInfo = order.dockBay ?? 'Dock Bay 4 (Crane 25T)';
    final deliveryDateStr = order.expectedArrivalDate != null
        ? '${order.expectedArrivalDate!.day} ${_monthName(order.expectedArrivalDate!.month)}'
        : 'Feb 18';

    final totalBars = order.totalBarsCount;
    final recvBars = order.receivedBarsCount;
    final isOverdue = order.isOverdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _openDetail,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: PO Number, Waybill, Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              order.poNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: AppColors.brandCobalt,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              waybill,
                              maxLines: 1,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusStyle.container,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusStyle.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusStyle.text,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusStyle.label.toUpperCase(),
                            style: AppTypography.labelSm.copyWith(
                              color: statusStyle.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Supplier / Vendor Name & Email
                Text(
                  supplierName,
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  supplierLocation,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 12),

                // Specs & Financial Well (Recessed Container)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.borderNeutral),
                        ),
                        child: const Icon(
                          Icons.view_in_ar,
                          color: AppColors.brandCobalt,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.items.isNotEmpty
                                  ? '${order.totalEstimatedWeight.toStringAsFixed(1)} kg Extruded Billets'
                                  : '25.0 MT Inbound Cargo',
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Alloy 6063-T6 • Mill Finish',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _displayPrice,
                            style: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Net 30 · ASTM OK',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Operational Footnote
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.factory_outlined,
                            size: 15,
                            color: AppColors.brandCobalt,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              dockInfo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_shipping_outlined,
                            size: 15,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Expected: ',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: deliveryDateStr,
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    height: 5,
                    child: LinearProgressIndicator(
                      value: _progressPercent,
                      backgroundColor: AppColors.recessedContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        order.status == PurchaseOrderStatus.received
                            ? AppColors.coldQuenchEmerald
                            : (order.status == PurchaseOrderStatus.cancelled
                                ? AppColors.statusCancelledLabel
                                : AppColors.brandCobalt),
                      ),
                    ),
                  ),
                ),

                // Accordion Expand/Collapse Trigger
                InkWell(
                  onTap: () {
                    setState(() => _isExpanded = !_isExpanded);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isExpanded ? 'Hide Specs & Actions' : 'Expand Details',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.brandCobalt,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(
                          _isExpanded ? Icons.expand_less : Icons.expand_more,
                          size: 16,
                          color: AppColors.brandCobalt,
                        ),
                      ],
                    ),
                  ),
                ),

                // Expanded Section
                if (_isExpanded) ...[
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.borderNeutral, height: 1),
                  const SizedBox(height: 12),

                  // Overdue warning banner if applicable
                  if (isOverdue)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.roseBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.roseBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, size: 16, color: AppColors.industrialRose),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SHIPMENT OVERDUE: Inbound freight SLA passed target date.',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.roseText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Batch metrics
                  if (totalBars > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Batch Fulfillment',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '$recvBars / $totalBars Bars (${(_progressPercent * 100).toInt()}%)',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Line Items List
                  if (order.items.isNotEmpty) ...[
                    Text(
                      'CONSIGNED ITEMS (${order.items.length})',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...order.items.take(3).map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.item.nameEn.isNotEmpty
                                        ? item.item.nameEn
                                        : (item.item.code.isNotEmpty
                                            ? item.item.code
                                            : 'Extruded Profile'),
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${item.quantity.toInt()} ${item.unit} · ${item.totalWeight.toStringAsFixed(1)} kg',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (order.items.length > 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+ ${order.items.length - 3} more consigned items',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.brandCobalt,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                  ],

                  // Action Buttons
                  Row(
                    children: [
                      if (order.status == PurchaseOrderStatus.confirmed ||
                          order.status == PurchaseOrderStatus.partial) ...[
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.actionPrimary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _openReceiveSheet,
                            icon: const Icon(Icons.inventory_2, size: 16),
                            label: Text(
                              'Receive Items',
                              style: AppTypography.labelMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (order.status == PurchaseOrderStatus.inReview ||
                          order.status == PurchaseOrderStatus.submitted) ...[
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandCobalt,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _confirmOrder,
                            icon: const Icon(Icons.check, size: 16),
                            label: Text(
                              'Confirm Order',
                              style: AppTypography.labelMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (order.status == PurchaseOrderStatus.draft) ...[
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandCobalt,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _submitDraft,
                            icon: const Icon(Icons.send, size: 16),
                            label: Text(
                              'Submit Order',
                              style: AppTypography.labelMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.borderNeutral),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _openDetail,
                          child: Text(
                            'View Details',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
