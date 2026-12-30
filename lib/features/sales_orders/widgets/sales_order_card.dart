import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/sales_order.dart';
import '../../../data/models/user.dart';

class SalesOrderCard extends StatefulWidget {
  final SalesOrder order;
  final User? currentUser;

  const SalesOrderCard({
    super.key,
    required this.order,
    this.currentUser,
  });

  @override
  State<SalesOrderCard> createState() => _SalesOrderCardState();
}

class _SalesOrderCardState extends State<SalesOrderCard> {
  bool _isExpanded = false;

  double get _progressPercent {
    switch (widget.order.status) {
      case SalesOrderStatus.draft:
        return 0.15;
      case SalesOrderStatus.preparation:
        return 0.45;
      case SalesOrderStatus.review:
        return 0.68;
      case SalesOrderStatus.painting:
        return 0.85;
      case SalesOrderStatus.completed:
        return 1.0;
      case SalesOrderStatus.cancelled:
        return 0.0;
    }
  }

  String get _displayPrice {
    final weight = widget.order.totalEstimatedWeight;
    final price = weight * 4.25; // standard extrusion quote rate
    if (price > 1000) {
      return '\$${(price / 1000).toStringAsFixed(1)}k';
    }
    return '\$${price.toStringAsFixed(0)}';
  }

  bool get _canEditOrder {
    final statusEditable = widget.order.status == SalesOrderStatus.draft ||
        widget.order.status == SalesOrderStatus.preparation ||
        widget.order.status == SalesOrderStatus.review;
    if (!statusEditable) return false;
    final role = widget.currentUser?.role;
    if (role == null) return true;
    return role == UserRole.superAdmin ||
        role == UserRole.admin ||
        role == UserRole.manager ||
        role == UserRole.operation;
  }

  void _showOrderNotesSheet(BuildContext context) {
    final notes = widget.order.notes?.trim() ?? '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          24 + MediaQuery.of(ctx).viewPadding.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderNeutral,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.sticky_note_2_outlined,
                  size: 20,
                  color: AppColors.brandCobalt,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Order Note · ${widget.order.orderNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineSm,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const Divider(color: AppColors.borderNeutral),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.45,
              ),
              child: SingleChildScrollView(
                child: Text(
                  notes.isNotEmpty ? notes : 'No notes recorded for this order.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = AppColors.getStatusStyle(widget.order.status.name);
    final customerName = widget.order.customerName ??
        (widget.order.customerId.isNotEmpty ? widget.order.customerId : 'Al Futtaim Glass & Aluminum');
    final customerLocation = widget.order.customerLocation ?? 'Plant 04 · Riyadh Industrial';
    final poNumber = widget.order.poNumber ?? 'PO-7882-AF';
    final bayInfo = widget.order.deliveryBay ?? 'Press Line 3 (Die #B-204)';
    final deliveryDateStr = widget.order.targetDispatchDate != null
        ? '${widget.order.targetDispatchDate!.day} ${_monthName(widget.order.targetDispatchDate!.month)}'
        : 'Feb 18';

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
          onTap: () {
            context.go('/orders/sales/detail?id=${widget.order.id}');
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Order Number, PO reference, Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.order.orderNumber,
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
                              poNumber,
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
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (widget.order.hasUnreadUpdate)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFF59E0B),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.notifications_active_outlined,
                                  size: 11,
                                  color: Color(0xFFB45309),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'UPDATED',
                                  style: AppTypography.labelSm.copyWith(
                                    color: const Color(0xFF92400E),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 9,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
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
                  ],
                ),

                const SizedBox(height: 8),

                // Customer Name
                Text(
                  customerName,
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  customerLocation,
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
                              widget.order.items.isNotEmpty
                                  ? '${widget.order.totalEstimatedWeight.toStringAsFixed(1)} kg Extruded Profiles'
                                  : '45.2 MT Extruded Profiles',
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.order.color != null && widget.order.color!.isNotEmpty
                                  ? 'Alloy 6063-T6 • ${widget.order.color}'
                                  : 'Alloy 6063-T6 • Mill Finish',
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
                            'LC At Sight',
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
                              bayInfo,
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
                                    text: 'Delivery: ',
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
                        widget.order.status == SalesOrderStatus.cancelled
                            ? AppColors.statusCancelledLabel
                            : AppColors.brandCobalt,
                      ),
                    ),
                  ),
                ),

                // Compact Order Notes Strip & Quick Edit Row
                if ((widget.order.notes != null &&
                        widget.order.notes!.trim().isNotEmpty) ||
                    _canEditOrder) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (widget.order.notes != null &&
                          widget.order.notes!.trim().isNotEmpty)
                        Expanded(
                          child: InkWell(
                            onTap: () => _showOrderNotesSheet(context),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.recessedContainerLow,
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: AppColors.borderNeutral),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.sticky_note_2_outlined,
                                    size: 14,
                                    color: AppColors.brandCobalt,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      widget.order.notes!.trim(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                      if (_canEditOrder) ...[
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.brandCobalt,
                            side: const BorderSide(
                              color: AppColors.borderNeutral,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 14),
                          label: Text(
                            'Edit',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.brandCobalt,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            context.go(
                              AppRoutes.salesOrderEdit(widget.order.id),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],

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

                // Expanded Drawer
                if (_isExpanded) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.borderNeutral),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainerLow,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.borderNeutral),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tolerance Spec',
                                style: AppTypography.labelSm.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'EN 12020-2 Standard',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainerLow,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.borderNeutral),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Anodizing Finish',
                                style: AppTypography.labelSm.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.order.isPainting
                                    ? (widget.order.color ?? 'Powder Coated')
                                    : 'Natural 15 Micron',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.actionPrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            icon: const Icon(Icons.insights, size: 15),
                            label: Text(
                              'Line Telemetry',
                              style: AppTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Line Telemetry: Press Line 3 running at 104% nominal feed.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.borderNeutral),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            icon: const Icon(Icons.list_alt, size: 15),
                            label: Text(
                              'View BOQ / Items',
                              style: AppTypography.labelSm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              context.go('/orders/sales/detail?id=${widget.order.id}');
                            },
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

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return 'Feb';
  }
}
