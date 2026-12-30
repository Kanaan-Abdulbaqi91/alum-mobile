import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/notifications_theme.dart';

class NotificationsBottomNavBar extends StatelessWidget {
  final ValueChanged<int> onTabSelected;
  final int selectedIndex;

  const NotificationsBottomNavBar({
    super.key,
    required this.onTabSelected,
    this.selectedIndex = 3, // Default to Alerts/Notifications tab (index 3)
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xE6F8F9FF), // 90% opacity #F8F9FF
            border: Border(
              top: BorderSide(
                color: NotificationsTheme.borderHairline,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, -1),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavBarItem(
                    index: 0,
                    label: 'Operations',
                    icon: Icons.precision_manufacturing_outlined,
                    isSelected: selectedIndex == 0,
                    onTap: () => onTabSelected(0),
                  ),
                  _NavBarItem(
                    index: 1,
                    label: 'Inventory',
                    icon: Icons.inventory_2_outlined,
                    isSelected: selectedIndex == 1,
                    onTap: () => onTabSelected(1),
                  ),
                  _NavBarItem(
                    index: 2,
                    label: 'Orders',
                    icon: Icons.assignment_outlined,
                    isSelected: selectedIndex == 2,
                    onTap: () => onTabSelected(2),
                  ),
                  _NavBarItem(
                    index: 3,
                    label: 'Alerts',
                    icon: Icons.warning_amber_rounded,
                    isSelected: selectedIndex == 3,
                    onTap: () => onTabSelected(3),
                  ),
                  _NavBarItem(
                    index: 4,
                    label: 'More',
                    icon: Icons.grid_view_outlined,
                    isSelected: selectedIndex == 4,
                    onTap: () => onTabSelected(4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final int index;
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = NotificationsTheme.secondary;
    const inactiveColor = NotificationsTheme.onSurfaceVariant;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: NotificationsTheme.labelSm(
                  color: isSelected ? activeColor : inactiveColor,
                  weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
