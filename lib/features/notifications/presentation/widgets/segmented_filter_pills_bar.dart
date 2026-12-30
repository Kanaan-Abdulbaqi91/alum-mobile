import 'package:flutter/material.dart';
import '../../data/models/plant_notification_model.dart';
import '../../theme/notifications_theme.dart';

class SegmentedFilterPillsBar extends StatelessWidget {
  final NotificationCategory selectedFilter;
  final int countAll;
  final int countProduction;
  final int countCommercial;
  final int countSecurity;
  final int countSystem;
  final ValueChanged<NotificationCategory> onSelectFilter;

  const SegmentedFilterPillsBar({
    super.key,
    required this.selectedFilter,
    required this.countAll,
    required this.countProduction,
    required this.countCommercial,
    required this.countSecurity,
    required this.countSystem,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    final filters = [
      (NotificationCategory.all, 'All', countAll),
      (NotificationCategory.production, 'Production', countProduction),
      (NotificationCategory.commercial, 'Commercial', countCommercial),
      (NotificationCategory.security, 'Security & IAM', countSecurity),
      (NotificationCategory.system, 'System', countSystem),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: filters.map((item) {
          final isSelected = selectedFilter == item.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _FilterPill(
              label: item.$2,
              count: item.$3,
              isSelected: isSelected,
              onTap: () => onSelectFilter(item.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? NotificationsTheme.primary
              : NotificationsTheme.surfaceContainer,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusPill),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: NotificationsTheme.labelSm(
                color: isSelected
                    ? NotificationsTheme.onPrimary
                    : NotificationsTheme.onSurfaceVariant,
                weight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? NotificationsTheme.surfaceContainerLowest
                    : NotificationsTheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(NotificationsTheme.radiusPill),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  fontFamily: 'JetBrains Mono',
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? NotificationsTheme.primary
                      : NotificationsTheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
