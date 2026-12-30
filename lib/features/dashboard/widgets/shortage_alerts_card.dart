import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/alert_item.dart';
import '../theme/dashboard_style.dart';

class ShortageAlertsCard extends StatelessWidget {
  final List<AlertItem> criticalAlerts;
  final String activeLocale;
  final VoidCallback onTriggerReplenish;
  final ValueChanged<AlertItem>? onAlertTapped;

  const ShortageAlertsCard({
    super.key,
    required this.criticalAlerts,
    required this.activeLocale,
    required this.onTriggerReplenish,
    this.onAlertTapped,
  });

  @override
  Widget build(BuildContext context) {
    final topAlerts = criticalAlerts.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: DashboardStyle.cardDecoration(
          background: AppColors.surfaceContainerLowest,
          borderColor: AppColors.roseBorder.withValues(alpha: 0.7),
          radius: 12,
          shadows: [
            BoxShadow(
              color: AppColors.industrialRose.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Alert Icon and Shortage Badge
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.roseBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.industrialRose,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Critical Low-Stock Alerts',
                        style: DashboardStyle.titleSmall(color: AppColors.slate900),
                      ),
                      Text(
                        'Items currently at or below minimum threshold',
                        style: DashboardStyle.labelCaption(color: AppColors.slate500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.roseBg,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: AppColors.roseBorder),
                  ),
                  child: Text(
                    '${criticalAlerts.length} Critical',
                    style: DashboardStyle.monoBadge(color: AppColors.roseText, fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: DashboardStyle.cardOutline, height: 1),
            const SizedBox(height: 12),

            // Top Shortage Items
            if (topAlerts.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Center(
                  child: Text(
                    'No critical shortage items at this time',
                    style: DashboardStyle.bodySmall(color: AppColors.slate500),
                  ),
                ),
              ),
            ] else ...[
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: topAlerts.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final alert = topAlerts[index];
                  final displayName = alert.localizedName(activeLocale);

                  return InkWell(
                    onTap: onAlertTapped != null
                        ? () => onAlertTapped!(alert)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: DashboardStyle.cardOutline, width: 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: DashboardStyle.titleSmall(color: AppColors.slate900).copyWith(fontSize: 13),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      alert.itemCode,
                                      style: DashboardStyle.monoLabel(color: AppColors.slate600, fontSize: 11),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      ' • ${alert.location}',
                                      style: DashboardStyle.bodySmall(color: AppColors.slate500).copyWith(fontSize: 11),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Shortage quantity badge
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${alert.quantity.toInt()} left',
                                style: DashboardStyle.monoBadge(
                                  color: AppColors.industrialRose,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                'Min ${alert.threshold.toInt()}',
                                style: DashboardStyle.monoLabel(color: AppColors.slate500, fontSize: 10),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  );
                },
              ),
            ],
            const SizedBox(height: 14),

            // Full-Width CTA Button
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onTriggerReplenish,
                icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                label: const Text('Trigger Replenish PO'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stitchPrimary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
