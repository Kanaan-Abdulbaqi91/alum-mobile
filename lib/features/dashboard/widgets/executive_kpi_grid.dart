import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class ExecutiveKpiGrid extends StatelessWidget {
  final int totalUniqueItems;
  final int totalStock;
  final double fulfillmentRate;
  final int lowStockItems;
  final int criticalShortages;
  final double trendPct;
  final bool isLoading;

  const ExecutiveKpiGrid({
    super.key,
    required this.totalUniqueItems,
    required this.totalStock,
    required this.fulfillmentRate,
    required this.lowStockItems,
    required this.criticalShortages,
    this.trendPct = 12.4,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,###');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Operational Telemetry',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DashboardStyle.titleMedium(),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: DashboardStyle.cardOutline, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, size: 12, color: AppColors.stitchSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'REAL-TIME',
                      style: DashboardStyle.monoBadge(color: AppColors.stitchSecondary, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              // 1. Total Unique Items
              _KpiCard(
                icon: Icons.inventory_2_outlined,
                iconColor: AppColors.stitchPrimary,
                label: 'Total Unique Items',
                valueText: numberFormat.format(totalUniqueItems),
                badge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldBg,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: AppColors.emeraldBorder.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.trending_up_rounded, size: 12, color: AppColors.coldQuenchEmerald),
                      const SizedBox(width: 2),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '+$trendPct%',
                          style: DashboardStyle.monoBadge(color: AppColors.emeraldText, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
                subtext: 'Catalog SKUs & Profiles',
              ),

              // 2. Total Stock
              _KpiCard(
                icon: Icons.warehouse_outlined,
                iconColor: AppColors.stitchSecondary,
                label: 'Total Stock (Bars)',
                valueText: numberFormat.format(totalStock),
                badge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: AppColors.anodizedCyan.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    'ACTIVE SHOP',
                    style: DashboardStyle.monoBadge(color: AppColors.stitchSecondary, fontSize: 9),
                  ),
                ),
                subtext: 'Across All 3 Plant Bays',
              ),

              // 3. Conversion / Fulfillment Rate
              _KpiCard(
                icon: Icons.task_alt_rounded,
                iconColor: AppColors.coldQuenchEmerald,
                label: 'Fulfillment Rate',
                valueText: '$fulfillmentRate%',
                badge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldBg,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Text(
                    'OPTIMAL',
                    style: DashboardStyle.monoBadge(color: AppColors.emeraldText, fontSize: 9),
                  ),
                ),
                progressValue: (fulfillmentRate / 100).clamp(0.0, 1.0),
                subtext: 'Target: 95.0% Sprint Goal',
              ),

              // 4. Low Stock Tasks
              _KpiCard(
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.industrialRose,
                label: 'Low Stock Tasks',
                valueText: '$lowStockItems',
                badge: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.roseBg,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: AppColors.roseBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppColors.industrialRose,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$criticalShortages Critical',
                        style: DashboardStyle.monoBadge(color: AppColors.roseText, fontSize: 9),
                      ),
                    ],
                  ),
                ),
                isCritical: true,
                subtext: 'Requires Immediate PO',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String valueText;
  final Widget badge;
  final String subtext;
  final double? progressValue;
  final bool isCritical;

  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.valueText,
    required this.badge,
    required this.subtext,
    this.progressValue,
    this.isCritical = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: DashboardStyle.cardDecoration(
        background: AppColors.surfaceContainerLowest,
        borderColor: isCritical ? AppColors.roseBorder.withValues(alpha: 0.6) : DashboardStyle.cardOutline,
        radius: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header Row: Icon + Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: badge,
                ),
              ),
            ],
          ),

          // Middle: Numerical Value in JetBrains Mono
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              valueText,
              style: DashboardStyle.monoKpiValue(
                color: isCritical ? AppColors.industrialRose : AppColors.slate900,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Label
          Text(
            label,
            style: DashboardStyle.titleSmall(color: AppColors.slate700).copyWith(fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          // Optional Progress or Subtitle
          if (progressValue != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(9999),
              child: LinearProgressIndicator(
                value: progressValue,
                minHeight: 4,
                backgroundColor: AppColors.slate100,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.stitchSecondary),
              ),
            ),
          ] else ...[
            Text(
              subtext,
              style: DashboardStyle.labelCaption(color: AppColors.slate500).copyWith(fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
