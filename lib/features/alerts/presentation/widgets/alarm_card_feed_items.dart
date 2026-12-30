import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/models/plant_alarm_item.dart';
import 'pressure_sparkline_painter.dart';

class PlantAlarmCard extends StatelessWidget {
  final PlantAlarmItem alarm;
  final VoidCallback onAcknowledge;
  final VoidCallback? onPrimaryAction;

  const PlantAlarmCard({
    super.key,
    required this.alarm,
    required this.onAcknowledge,
    this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1C30),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Icon + Badge + Code + Time + Metric
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildLeadingIcon(),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                flex: 2,
                                child: Text(
                                  alarm.badgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelSm.copyWith(
                                    color: _badgeColor(),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                flex: 1,
                                child: Text(
                                  alarm.code,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.outline,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${alarm.location} · ${alarm.timeAgo}',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildMetricPill(),
            ],
          ),

          const SizedBox(height: 10),

          // Title & Narrative
          Text(
            alarm.title,
            style: AppTypography.headlineSm.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            alarm.narrative,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),

          // Specific Widget Content: Sparkline (Press Line 2)
          if (alarm.id == 'alarm-line-2' || alarm.deltaLabel?.contains('%') == true) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pressure Curve (T-30m)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          alarm.deltaLabel ?? '-21.1% Critical Delta',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.stitchError,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const PressureSparklineWidget(
                    width: 120,
                    height: 28,
                  ),
                ],
              ),
            ),
          ],

          // Specific Widget Content: Billets Image Banner
          if (alarm.imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 112,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      alarm.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF334155), Color(0xFF1E293B)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Icon(Icons.inventory_2, color: Colors.white38, size: 36),
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Color(0xCC000000),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              alarm.assetDetail ?? 'Billet 7in Diameter · Alloy 6063',
                              style: AppTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (alarm.deltaLabel != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.stitchError,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                alarm.deltaLabel!,
                                style: AppTypography.labelSm.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Dispatched Banner if already dispatched
          if (alarm.isDispatched) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.successContainer,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.emeraldBorder, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: AppColors.stitchSuccess),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Dispatched - ${alarm.dispatchedTeam ?? "Hydraulics Lead"} On Route',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSuccessContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Actions Row
          if (alarm.primaryActionType != AlarmActionType.none || !alarm.isAcknowledged) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (!alarm.isAcknowledged)
                  Expanded(
                    flex: alarm.primaryActionLabel != null ? 1 : 2,
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: onAcknowledge,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surfaceContainer,
                          foregroundColor: AppColors.onSurface,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: const Icon(Icons.done, size: 16),
                        label: Text(
                          'Acknowledge',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (alarm.primaryActionLabel != null && !alarm.isAcknowledged) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 38,
                      child: ElevatedButton.icon(
                        onPressed: onPrimaryAction,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryActionColor(),
                          foregroundColor: _primaryActionTextColor(),
                          elevation: 1,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        icon: Icon(_primaryActionIcon(), size: 16),
                        label: Text(
                          alarm.primaryActionLabel!,
                          style: AppTypography.bodySm.copyWith(
                            color: _primaryActionTextColor(),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeadingIcon() {
    Color bg;
    Color iconColor;
    IconData icon;

    switch (alarm.category) {
      case AlarmCategory.critical:
        bg = AppColors.errorContainer;
        iconColor = AppColors.onErrorContainer;
        icon = alarm.id == 'alarm-ingot-stock'
            ? Icons.inventory_2
            : Icons.emergency;
      case AlarmCategory.warning:
        bg = AppColors.surfaceContainerHigh;
        iconColor = AppColors.stitchWarning;
        icon = alarm.id == 'alarm-anodizing'
            ? Icons.device_thermostat
            : Icons.credit_card_off;
      case AlarmCategory.system:
        bg = AppColors.surfaceContainer;
        iconColor = AppColors.stitchSecondary;
        icon = Icons.cloud_done;
      case AlarmCategory.resolved:
        bg = AppColors.surfaceContainer;
        iconColor = AppColors.stitchSuccess;
        icon = Icons.check_circle_outline;
    }

    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: iconColor, size: 18),
    );
  }

  Color _badgeColor() {
    switch (alarm.category) {
      case AlarmCategory.critical:
        return AppColors.stitchError;
      case AlarmCategory.warning:
        return AppColors.stitchWarning;
      case AlarmCategory.system:
        return AppColors.stitchSecondary;
      case AlarmCategory.resolved:
        return AppColors.stitchSuccess;
    }
  }

  Widget _buildMetricPill() {
    Color bg;
    Color text;

    switch (alarm.metricStyle) {
      case AlarmMetricStyle.critical:
        bg = AppColors.errorContainer;
        text = AppColors.onErrorContainer;
      case AlarmMetricStyle.warning:
        bg = AppColors.surfaceContainer;
        text = AppColors.onSurface;
      case AlarmMetricStyle.success:
        bg = AppColors.surfaceContainer;
        text = AppColors.stitchSuccess;
      case AlarmMetricStyle.neutral:
        bg = AppColors.surfaceContainer;
        text = AppColors.onSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        alarm.metric,
        style: AppTypography.labelSm.copyWith(
          color: text,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _primaryActionColor() {
    switch (alarm.primaryActionType) {
      case AlarmActionType.dispatch:
        return AppColors.stitchPrimaryBlack;
      case AlarmActionType.createPo:
        return AppColors.stitchSecondary;
      case AlarmActionType.inspectTank:
      case AlarmActionType.reviewTerms:
        return AppColors.surfaceContainerHigh;
      default:
        return AppColors.stitchPrimaryBlack;
    }
  }

  Color _primaryActionTextColor() {
    switch (alarm.primaryActionType) {
      case AlarmActionType.dispatch:
      case AlarmActionType.createPo:
        return Colors.white;
      case AlarmActionType.inspectTank:
      case AlarmActionType.reviewTerms:
        return AppColors.onSurface;
      default:
        return Colors.white;
    }
  }

  IconData _primaryActionIcon() {
    switch (alarm.primaryActionType) {
      case AlarmActionType.dispatch:
        return Icons.engineering;
      case AlarmActionType.createPo:
        return Icons.shopping_cart_checkout;
      case AlarmActionType.inspectTank:
        return Icons.biotech;
      case AlarmActionType.reviewTerms:
        return Icons.rule;
      default:
        return Icons.arrow_forward;
    }
  }
}

class AllClearEmptyState extends StatelessWidget {
  const AllClearEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.verified,
              size: 24,
              color: AppColors.stitchSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'All Clear in this Domain',
            style: AppTypography.headlineSm.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No active unresolved alarms matching your selected filter. Operations are running within tolerance.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
