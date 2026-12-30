import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_colors.dart';
import '../dashboard_provider.dart';
import '../theme/dashboard_style.dart';

class ConsolidatedOrdersFeed extends StatelessWidget {
  final List<DashboardOrderItem> orders;
  final int activeFilterIndex;
  final ValueChanged<int> onFilterChanged;
  final ValueChanged<DashboardOrderItem> onOrderTapped;

  const ConsolidatedOrdersFeed({
    super.key,
    required this.orders,
    required this.activeFilterIndex,
    required this.onFilterChanged,
    required this.onOrderTapped,
  });

  @override
  Widget build(BuildContext context) {
    const filterOptions = ['All Orders', 'Sales Orders', 'Purchase Orders', 'Pending Review'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Text(
            'Recent Sales & Purchase Orders',
            style: DashboardStyle.titleMedium(),
          ),
          const SizedBox(height: 2),
          Text(
            'Consolidated registry across multi-tenant supply operations',
            style: DashboardStyle.bodySmall(color: AppColors.slate500),
          ),
          const SizedBox(height: 14),

          // Segmented Filter Tabs (Horizontal Scrollable / Distributed)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(filterOptions.length, (index) {
                final isSelected = activeFilterIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      filterOptions[index],
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? AppColors.white : AppColors.slate700,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => onFilterChanged(index),
                    selectedColor: AppColors.stitchPrimary,
                    backgroundColor: AppColors.surfaceContainerLow,
                    side: BorderSide(
                      color: isSelected ? AppColors.stitchPrimary : DashboardStyle.cardOutline,
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),

          // Order Cards List
          if (orders.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              decoration: DashboardStyle.cardDecoration(),
              child: Column(
                children: [
                  const Icon(Icons.inbox_outlined, size: 36, color: AppColors.slate400),
                  const SizedBox(height: 8),
                  Text(
                    'No orders matching selected criteria',
                    style: DashboardStyle.bodySmall(color: AppColors.slate500),
                  ),
                ],
              ),
            ),
          ] else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(
                  order: order,
                  onTap: () => onOrderTapped(order),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final DashboardOrderItem order;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final relativeTime = _formatRelativeDate(order.date);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: DashboardStyle.cardDecoration(
          background: AppColors.surfaceContainerLowest,
          radius: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Order Number (mono) + Type Chip + Timestamp
            Row(
              children: [
                Flexible(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      order.orderNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DashboardStyle.monoMetric(
                        color: AppColors.slate900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _TypeBadge(isSales: order.isSales),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    relativeTime,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: DashboardStyle.labelCaption(color: AppColors.slate500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Middle Row: Customer or Supplier Name & Category Subtitle
            Text(
              order.partyName,
              style: DashboardStyle.titleSmall(color: AppColors.slate900),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              order.partySubtitle,
              style: DashboardStyle.bodySmall(color: AppColors.slate500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Footer Row: Monetary Amount + Status Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        currencyFormatter.format(order.amount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DashboardStyle.monoMetric(
                          color: AppColors.slate900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: _StatusPill(status: order.status, label: order.statusLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatRelativeDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return 'Today, ${DateFormat('HH:mm').format(dt)}';
    } else if (diff.inHours < 24) {
      return 'Today, ${DateFormat('HH:mm').format(dt)}';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM d').format(dt);
    }
  }
}

class _TypeBadge extends StatelessWidget {
  final bool isSales;

  const _TypeBadge({required this.isSales});

  @override
  Widget build(BuildContext context) {
    final bg = isSales ? AppColors.surfaceContainerLow : AppColors.amberBg;
    final fg = isSales ? AppColors.stitchSecondary : AppColors.amberText;
    final label = isSales ? 'Sales' : 'Purchase';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: DashboardStyle.monoBadge(color: fg, fontSize: 10),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final UnifiedOrderStatus status;
  final String label;

  const _StatusPill({
    required this.status,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color dotColor;
    Color textColor;
    IconData? leadingIcon;

    switch (status) {
      case UnifiedOrderStatus.completed:
        bg = AppColors.emeraldBg;
        dotColor = AppColors.coldQuenchEmerald;
        textColor = AppColors.emeraldText;
        break;
      case UnifiedOrderStatus.inTransit:
        bg = AppColors.surfaceContainerLow;
        dotColor = AppColors.stitchSecondary;
        textColor = const Color(0xFF003EA8);
        break;
      case UnifiedOrderStatus.processing:
        bg = AppColors.amberBg;
        dotColor = AppColors.forgeAmber;
        textColor = AppColors.amberText;
        break;
      case UnifiedOrderStatus.pending:
        bg = AppColors.roseBg;
        dotColor = AppColors.industrialRose;
        textColor = AppColors.roseText;
        leadingIcon = Icons.warning_amber_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 12, color: dotColor),
            const SizedBox(width: 4),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: DashboardStyle.monoBadge(color: textColor, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
