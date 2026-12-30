import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../theme/dashboard_style.dart';

/// Live Store Status panels:
/// 1. Top Finish Batches (color swatch + qty -> `/inventory?colorId=`)
/// 2. Warehouse Locations (`sharePercent` progress bar -> `/inventory?locationId=`)
class FacilityTelemetryCard extends StatelessWidget {
  final StoreStatusData storeStatus;
  final ValueChanged<TopColorStat>? onColorTapped;
  final ValueChanged<TopLocationStat>? onLocationTapped;

  const FacilityTelemetryCard({
    super.key,
    required this.storeStatus,
    this.onColorTapped,
    this.onLocationTapped,
  });

  Color _parseHexColor(String? hex) {
    if (hex == null || hex.trim().isEmpty) return AppColors.stitchSecondary;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      if (val != null) return Color(val);
    } else if (cleaned.length == 8) {
      final val = int.tryParse(cleaned, radix: 16);
      if (val != null) return Color(val);
    }
    return AppColors.stitchSecondary;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          // Panel 1: Top Finish Batches (Colors)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: DashboardStyle.cardDecoration(
              background: AppColors.surfaceContainerLowest,
              radius: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.palette_outlined,
                        color: AppColors.stitchSecondary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top Finish Batches',
                            style: DashboardStyle.titleSmall(color: AppColors.slate900),
                          ),
                          Text(
                            'Live stock grouped by finish & coating color',
                            style: DashboardStyle.labelCaption(color: AppColors.slate500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (storeStatus.topColors.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Center(
                      child: Text(
                        'No finish batch data available',
                        style: DashboardStyle.bodySmall(color: AppColors.slate500),
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: storeStatus.topColors.map((colorStat) {
                      final swatch = _parseHexColor(colorStat.hexCode);
                      return InkWell(
                        onTap: onColorTapped != null
                            ? () => onColorTapped!(colorStat)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: DashboardStyle.cardOutline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: swatch,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.slate300,
                                    width: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  colorStat.name,
                                  style: DashboardStyle.bodySmall(
                                          color: AppColors.slate900)
                                      .copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  '${colorStat.totalQuantity}',
                                  style: DashboardStyle.monoBadge(
                                    color: AppColors.stitchSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Panel 2: Warehouse Locations
          Container(
            padding: const EdgeInsets.all(16),
            decoration: DashboardStyle.cardDecoration(
              background: AppColors.surfaceContainerLowest,
              radius: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.warehouse_rounded,
                        color: AppColors.stitchSecondary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Warehouse Locations',
                            style: DashboardStyle.titleSmall(color: AppColors.slate900),
                          ),
                          Text(
                            'Live stock distribution across storage zones',
                            style: DashboardStyle.labelCaption(color: AppColors.slate500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (storeStatus.totalStock > 0)
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(9999),
                          border: Border.all(color: DashboardStyle.cardOutline),
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${storeStatus.totalStock} pcs',
                            style: DashboardStyle.monoBadge(
                              color: AppColors.stitchSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (storeStatus.topLocations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Center(
                      child: Text(
                        'No warehouse location data available',
                        style: DashboardStyle.bodySmall(color: AppColors.slate500),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: storeStatus.topLocations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final loc = storeStatus.topLocations[index];
                      final clampedShare = loc.sharePercent.clamp(0.0, 100.0);
                      final progress = (clampedShare / 100.0).clamp(0.0, 1.0);

                      return InkWell(
                        onTap: onLocationTapped != null
                            ? () => onLocationTapped!(loc)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      loc.name,
                                      style: DashboardStyle.titleSmall(
                                              color: AppColors.slate800)
                                          .copyWith(fontSize: 13),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      '${loc.totalQuantity} (${clampedShare.toStringAsFixed(0)}%)',
                                      style: DashboardStyle.monoBadge(
                                        color: AppColors.stitchSecondary,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(9999),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  backgroundColor: AppColors.slate100,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppColors.stitchSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
