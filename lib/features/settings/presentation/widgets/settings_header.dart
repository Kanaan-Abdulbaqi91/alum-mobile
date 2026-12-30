import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/providers/plant_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../settings_providers.dart';

class SettingsHeader extends ConsumerWidget {
  const SettingsHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final canManage = user?.canManageTenant ?? false;
    final plant = ref.watch(plantProvider);
    final selectedTab = ref.watch(settingsTabProvider);
    final settingsState = ref.watch(settingsControllerProvider);

    // Format plant short name (e.g. "PLANT 04")
    String plantShort = plant.name.split('·').first.split('•').first.trim().toUpperCase();
    if (plantShort.length > 12) {
      plantShort = plant.id.toUpperCase();
    }

    // Sync status string
    final String statusText;
    final Color statusColor;
    if (settingsState.isSaving) {
      statusText = '● Saving...';
      statusColor = AppColors.brandPrimary;
    } else if (settingsState.isDirty) {
      statusText = '● Unsaved changes';
      statusColor = AppColors.warning;
    } else {
      final timeStr = settingsState.lastSavedTime != null
          ? DateFormat('h:mm a').format(settingsState.lastSavedTime!)
          : '10:42 AM';
      statusText = '● Saved $timeStr';
      statusColor = AppColors.coldQuenchEmerald;
    }

    final List<SettingsTab> tabs = [
      if (canManage && !settingsState.permissionDenied) SettingsTab.company,
      SettingsTab.account,
      SettingsTab.security,
      SettingsTab.alerts,
      SettingsTab.machinery,
      SettingsTab.billing,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // App Bar / Top Navigation
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: AppColors.textPrimary,
                  onPressed: () => context.pop(),
                  tooltip: 'Back',
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Settings & Preferences',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineSm.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    plantShort,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Live Status & Sub-bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'WORKSPACE SYNC',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 0.8,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    settingsState.isSaving ? Icons.sync : Icons.cloud_done,
                    size: 16,
                    color: AppColors.coldQuenchEmerald,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Horizontal Category Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: tabs.map((tab) {
              final isSelected = tab == selectedTab;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: _CategoryPill(
                  tab: tab,
                  isSelected: isSelected,
                  onTap: () {
                    ref.read(settingsTabProvider.notifier).selectTab(tab);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final SettingsTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String label;

    switch (tab) {
      case SettingsTab.company:
        icon = Icons.domain;
        label = 'Company';
        break;
      case SettingsTab.account:
        icon = Icons.manage_accounts;
        label = 'Account';
        break;
      case SettingsTab.security:
        icon = Icons.security;
        label = 'Security & 2FA';
        break;
      case SettingsTab.alerts:
        icon = Icons.notifications_active;
        label = 'Alerts';
        break;
      case SettingsTab.machinery:
        icon = Icons.precision_manufacturing;
        label = 'Machinery';
        break;
      case SettingsTab.billing:
        icon = Icons.receipt_long;
        label = 'Billing & License';
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.stitchPrimaryBlack : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.bodySm.copyWith(
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
