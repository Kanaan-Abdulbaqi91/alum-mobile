import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/alerts_provider.dart';

class SegmentedAlarmTabs extends StatelessWidget {
  final AlertsFilter selectedFilter;
  final int totalCount;
  final int criticalCount;
  final int warningCount;
  final int systemCount;
  final ValueChanged<AlertsFilter> onSelectFilter;

  const SegmentedAlarmTabs({
    super.key,
    required this.selectedFilter,
    required this.totalCount,
    required this.criticalCount,
    required this.warningCount,
    required this.systemCount,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTab(
              filter: AlertsFilter.all,
              label: 'All ($totalCount)',
            ),
            const SizedBox(width: 4),
            _buildTab(
              filter: AlertsFilter.critical,
              label: 'Critical ($criticalCount)',
              indicatorColor: AppColors.stitchError,
            ),
            const SizedBox(width: 4),
            _buildTab(
              filter: AlertsFilter.warning,
              label: 'Warning ($warningCount)',
              indicatorColor: AppColors.stitchWarning,
            ),
            const SizedBox(width: 4),
            _buildTab(
              filter: AlertsFilter.system,
              label: 'System ($systemCount)',
              indicatorColor: AppColors.stitchSecondary,
            ),
            const SizedBox(width: 4),
            _buildTab(
              filter: AlertsFilter.resolved,
              label: 'Resolved',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab({
    required AlertsFilter filter,
    required String label,
    Color? indicatorColor,
  }) {
    final isSelected = selectedFilter == filter;

    return GestureDetector(
      onTap: () => onSelectFilter(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0F000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (indicatorColor != null) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: isSelected
                    ? AppColors.onSurface
                    : AppColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
