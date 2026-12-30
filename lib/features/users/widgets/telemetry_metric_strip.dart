import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class TelemetryMetricStrip extends StatelessWidget {
  final int totalTeam;
  final int activeOnShift;
  final int inactiveIdle;

  const TelemetryMetricStrip({
    super.key,
    required this.totalTeam,
    required this.activeOnShift,
    required this.inactiveIdle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow, // #EFF4FF
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Block 1: Total Team
          Expanded(
            child: _buildMetricTile(
              label: 'TOTAL TEAM',
              value: totalTeam.toString().padLeft(2, '0'),
              valueColor: AppColors.onSurface,
              subtext: 'users',
              subtextColor: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 4),

          // Block 2: Active
          Expanded(
            child: _buildMetricTile(
              label: 'ACTIVE',
              indicatorDotColor: AppColors.stitchSuccess,
              value: activeOnShift.toString().padLeft(2, '0'),
              valueColor: AppColors.stitchSuccess,
              subtext: 'on-shift',
              subtextColor: AppColors.stitchSuccess.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(width: 4),

          // Block 3: Inactive
          Expanded(
            child: _buildMetricTile(
              label: 'INACTIVE',
              indicatorDotColor: AppColors.stitchWarning,
              value: inactiveIdle.toString().padLeft(2, '0'),
              valueColor: AppColors.onSurfaceVariant,
              subtext: 'idle/off',
              subtextColor: AppColors.onSurfaceVariant.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    Color? indicatorDotColor,
    required String value,
    required Color valueColor,
    required String subtext,
    required Color subtextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest, // #FFFFFF
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (indicatorDotColor != null) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: indicatorDotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 10,
                    letterSpacing: 0.04,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.headlineMd.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.015,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  subtext,
                  style: AppTypography.labelSm.copyWith(
                    color: subtextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
