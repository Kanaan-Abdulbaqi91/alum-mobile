import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class RolesTelemetryKpi extends StatelessWidget {
  final int definedRoles;
  final int assignedUsers;
  final int violations;

  const RolesTelemetryKpi({
    super.key,
    required this.definedRoles,
    required this.assignedUsers,
    required this.violations,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Card 1: Defined Roles
        Expanded(
          child: _buildKpiCard(
            label: 'DEFINED',
            icon: Icons.verified_user,
            iconColor: AppColors.electricCobalt,
            number: '$definedRoles',
            unit: 'Roles',
            progressFraction: 1.0,
            progressColor: AppColors.electricCobalt,
          ),
        ),
        const SizedBox(width: 8),

        // Card 2: Assigned Staff
        Expanded(
          child: _buildKpiCard(
            label: 'ASSIGNED',
            icon: Icons.group,
            iconColor: AppColors.stitchPrimaryBlack,
            number: '$assignedUsers',
            unit: 'Users',
            progressFraction: 0.8,
            progressColor: AppColors.stitchPrimaryBlack,
          ),
        ),
        const SizedBox(width: 8),

        // Card 3: Security Violations
        Expanded(
          child: _buildKpiCard(
            label: 'VIOLATIONS',
            icon: Icons.check_circle,
            iconColor: AppColors.coldQuenchEmerald,
            number: '$violations',
            unit: 'Active',
            numberColor: AppColors.coldQuenchEmerald,
            unitColor: AppColors.coldQuenchEmerald.withValues(alpha: 0.8),
            labelColor: AppColors.coldQuenchEmerald,
            progressFraction: 1.0,
            progressColor: AppColors.coldQuenchEmerald,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String label,
    required IconData icon,
    required Color iconColor,
    required String number,
    required String unit,
    Color? numberColor,
    Color? unitColor,
    Color? labelColor,
    required double progressFraction,
    required Color progressColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest, // #FFFFFF
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header: Label & Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.02,
                    color: labelColor ?? AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                icon,
                size: 15,
                color: iconColor,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Numbers & Unit
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                number,
                style: AppTypography.headlineMd.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.015,
                  color: numberColor ?? AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  unit,
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: unitColor ?? AppColors.outline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Micro Progress Bar
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressFraction.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: progressColor,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
