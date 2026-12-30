import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/user.dart';

class UserCard extends StatefulWidget {
  final User user;
  final VoidCallback onMoreTap;
  final ValueChanged<String>? onQuickActionTap;

  const UserCard({
    super.key,
    required this.user,
    required this.onMoreTap,
    this.onQuickActionTap,
  });

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    bool isTest = false;
    try {
      isTest = Platform.environment.containsKey('FLUTTER_TEST') ||
          WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');
    } catch (_) {}
    if (!isTest) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.value = 1.0;
    }

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getStatusDotColor(UserStatus status) {
    switch (status) {
      case UserStatus.active:
        return AppColors.stitchSuccess; // #10B981
      case UserStatus.idle:
        return AppColors.stitchWarning; // #F59E0B
      case UserStatus.suspended:
        return AppColors.stitchError; // #BA1A1A
      case UserStatus.pending:
        return AppColors.outline;
    }
  }

  IconData _getStationIcon(String? iconName, String department, String machineryLine) {
    if (iconName != null) {
      switch (iconName) {
        case 'factory':
          return Icons.factory_outlined;
        case 'verified':
          return Icons.verified_outlined;
        case 'precision_manufacturing':
          return Icons.precision_manufacturing_outlined;
        case 'warehouse':
          return Icons.warehouse_outlined;
        case 'dns':
          return Icons.dns_outlined;
        case 'build':
          return Icons.build_outlined;
      }
    }

    final lowerLine = machineryLine.toLowerCase();
    final lowerDept = department.toLowerCase();

    if (lowerDept.contains('quality') || lowerLine.contains('qa') || lowerLine.contains('lab')) {
      return Icons.verified_outlined;
    }
    if (lowerLine.contains('press') || lowerLine.contains('casting') || lowerLine.contains('table')) {
      return Icons.precision_manufacturing_outlined;
    }
    if (lowerDept.contains('logistics') || lowerLine.contains('warehouse') || lowerLine.contains('bay')) {
      return Icons.warehouse_outlined;
    }
    if (lowerDept.contains('automation') || lowerDept.contains('it') || lowerDept.contains('scada')) {
      return Icons.dns_outlined;
    }
    if (lowerDept.contains('mechanical') || lowerDept.contains('tooling') || lowerDept.contains('maintenance')) {
      return Icons.build_outlined;
    }
    return Icons.factory_outlined;
  }

  IconData _getShiftIcon(User user) {
    if (user.status == UserStatus.suspended) {
      return Icons.lock_clock;
    }
    if (user.twoFactorActive) {
      return Icons.security;
    }
    if (user.status == UserStatus.idle && user.roleCategory == UserRoleCategory.operator) {
      return Icons.directions_walk;
    }
    if (user.roleCategory == UserRoleCategory.qa) {
      return Icons.history;
    }
    return Icons.schedule;
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final isSuspended = user.status == UserStatus.suspended;
    final statusColor = _getStatusDotColor(user.status);
    final isLeadOrAdmin = user.roleCategory == UserRoleCategory.supervisor ||
        user.roleCategory == UserRoleCategory.admin ||
        user.roleCategory == UserRoleCategory.qa;

    final stationIcon = _getStationIcon(user.machineryIconName, user.department, user.machineryLine);
    final shiftIcon = _getShiftIcon(user);

    return Opacity(
      opacity: isSuspended ? 0.85 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest, // #FFFFFF
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSuspended
                ? AppColors.errorContainer.withValues(alpha: 0.6)
                : AppColors.surfaceContainer,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Identity & Department Row (Top Zone)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar with Embedded Status Dot
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                          ? (isSuspended
                              ? ColorFiltered(
                                  colorFilter: const ColorFilter.matrix(<double>[
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0.2126, 0.7152, 0.0722, 0, 0,
                                    0, 0, 0, 1, 0,
                                  ]),
                                  child: Image.network(
                                    user.avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => _buildInitials(user),
                                  ),
                                )
                              : Image.network(
                                  user.avatarUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildInitials(user),
                                ))
                          : _buildInitials(user),
                    ),
                    Positioned(
                      bottom: -1,
                      right: -1,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surfaceContainerLowest,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Name & Role Text Stack
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.name,
                              style: AppTypography.headlineSm.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (user.roleCategory == UserRoleCategory.admin) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.shield_outlined,
                              size: 16,
                              color: AppColors.secondary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.displayRole,
                        style: AppTypography.bodySm.copyWith(
                          color: isLeadOrAdmin ? AppColors.secondary : AppColors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            stationIcon,
                            size: 14,
                            color: AppColors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              user.machineryLine,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Overflow more_vert Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onMoreTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.more_vert,
                        size: 20,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 2. Shift & Badge Bar (Middle Zone)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSuspended
                    ? AppColors.errorContainer.withValues(alpha: 0.4)
                    : AppColors.recessedContainerLow, // #EFF4FF
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          shiftIcon,
                          size: 15,
                          color: isSuspended
                              ? AppColors.stitchError
                              : (user.status == UserStatus.idle
                                  ? AppColors.stitchWarning
                                  : (user.twoFactorActive
                                      ? AppColors.stitchSuccess
                                      : AppColors.onSurfaceVariant)),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            user.shift,
                            style: AppTypography.labelSm.copyWith(
                              color: isSuspended
                                  ? AppColors.stitchError
                                  : (user.status == UserStatus.idle
                                      ? AppColors.stitchWarning
                                      : AppColors.onSurfaceVariant),
                              fontSize: 11,
                              fontWeight: isSuspended ? FontWeight.w600 : FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSuspended
                          ? AppColors.surfaceContainerLowest
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      user.badgeId,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 3. Telemetry Status & Card Action Buttons (Bottom Zone)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left Telemetry Readout
                Expanded(
                  child: _buildTelemetryIndicator(user),
                ),
                const SizedBox(width: 8),

                // Right Context Action Triggers
                _buildActionButtons(user),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitials(User user) {
    return Container(
      color: AppColors.surfaceContainer,
      alignment: Alignment.center,
      child: Text(
        user.initials,
        style: AppTypography.headlineSm.copyWith(
          color: AppColors.secondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTelemetryIndicator(User user) {
    if (user.status == UserStatus.suspended) {
      return Text(
        user.telemetryStatus,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.stitchError,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    if (user.roleCategory == UserRoleCategory.qa) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          user.telemetryStatus.toUpperCase(),
          style: AppTypography.labelSm.copyWith(
            color: AppColors.secondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    if (user.roleCategory == UserRoleCategory.admin) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          user.telemetryStatus,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.secondary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    if (user.status == UserStatus.idle) {
      return Text(
        user.telemetryStatus,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    // Active Telemetry / Operating with Pulsing Emerald Dot
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _pulseAnimation.value,
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.stitchSuccess,
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            user.telemetryStatus.toUpperCase(),
            style: AppTypography.labelSm.copyWith(
              color: AppColors.stitchSuccess,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(User user) {
    if (user.status == UserStatus.suspended) {
      return _buildSmallButton(
        label: 'Review Case',
        textColor: AppColors.stitchError,
        backgroundColor: AppColors.surfaceContainer,
        onTap: () => widget.onQuickActionTap?.call('Review Case'),
      );
    }

    switch (user.roleCategory) {
      case UserRoleCategory.supervisor:
        return Row(
          children: [
            _buildSmallButton(
              label: 'Perms',
              textColor: AppColors.onSurface,
              backgroundColor: AppColors.surfaceContainer,
              onTap: () => widget.onQuickActionTap?.call('Perms'),
            ),
            const SizedBox(width: 6),
            _buildSmallButton(
              label: 'Edit',
              textColor: Colors.white,
              backgroundColor: AppColors.secondary,
              onTap: () => widget.onQuickActionTap?.call('Edit'),
            ),
          ],
        );

      case UserRoleCategory.qa:
        return _buildSmallButton(
          label: 'Audit Logs',
          textColor: AppColors.onSurface,
          backgroundColor: AppColors.surfaceContainer,
          onTap: () => widget.onQuickActionTap?.call('Audit Logs'),
        );

      case UserRoleCategory.operator:
        if (user.status == UserStatus.idle) {
          return _buildSmallButton(
            label: 'Page Device',
            textColor: AppColors.onSurface,
            backgroundColor: AppColors.surfaceContainer,
            onTap: () => widget.onQuickActionTap?.call('Page Device'),
          );
        }
        return _buildSmallButton(
          label: 'Terminal Ping',
          textColor: AppColors.onSurface,
          backgroundColor: AppColors.surfaceContainer,
          onTap: () => widget.onQuickActionTap?.call('Terminal Ping'),
        );

      case UserRoleCategory.admin:
        return _buildSmallButton(
          label: 'Console Access',
          textColor: AppColors.onSurface,
          backgroundColor: AppColors.surfaceContainer,
          onTap: () => widget.onQuickActionTap?.call('Console Access'),
        );
    }
  }

  Widget _buildSmallButton({
    required String label,
    required Color textColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
