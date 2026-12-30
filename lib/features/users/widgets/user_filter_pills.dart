import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class UserFilterPills extends StatelessWidget {
  final String activeCategory;
  final Map<String, int> counts;
  final ValueChanged<String> onCategorySelected;

  const UserFilterPills({
    super.key,
    required this.activeCategory,
    required this.counts,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'key': 'all', 'label': 'All'},
      {'key': 'supervisor', 'label': 'Supervisors'},
      {'key': 'operator', 'label': 'Operators'},
      {'key': 'qa', 'label': 'Quality QA'},
      {'key': 'admin', 'label': 'Admins'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < categories.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buildFilterPill(
                label: categories[i]['label']!,
                count: counts[categories[i]['key']!] ?? 0,
                isSelected: activeCategory == categories[i]['key'],
                onTap: () => onCategorySelected(categories[i]['key']!),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.stitchPrimary // #0F172A
              : AppColors.surfaceContainerLowest, // #FFFFFF
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected
                ? AppColors.stitchPrimary
                : AppColors.surfaceContainerHigh,
            width: 1,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              count.toString(),
              style: AppTypography.labelSm.copyWith(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.75)
                    : AppColors.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
