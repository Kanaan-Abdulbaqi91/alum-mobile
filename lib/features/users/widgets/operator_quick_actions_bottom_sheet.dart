import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../../data/models/user.dart';

class OperatorQuickActionsBottomSheet extends StatelessWidget {
  final User user;
  final VoidCallback onResetPasswordOtp;
  final VoidCallback onAssignRole;
  final VoidCallback onSuspendCredentials;
  final VoidCallback? onReactivate;

  const OperatorQuickActionsBottomSheet({
    super.key,
    required this.user,
    required this.onResetPasswordOtp,
    required this.onAssignRole,
    required this.onSuspendCredentials,
    this.onReactivate,
  });

  static Future<void> show(
    BuildContext context, {
    required User user,
    required VoidCallback onResetPasswordOtp,
    required VoidCallback onAssignRole,
    required VoidCallback onSuspendCredentials,
    VoidCallback? onReactivate,
  }) {
    HapticFeedback.lightImpact();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OperatorQuickActionsBottomSheet(
        user: user,
        onResetPasswordOtp: onResetPasswordOtp,
        onAssignRole: onAssignRole,
        onSuspendCredentials: onSuspendCredentials,
        onReactivate: onReactivate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final isSuspended = user.status == UserStatus.suspended;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color(0x20000000),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: bottomInset + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle (w-10 h-1, rounded-full, background #E5EEFF)
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'OPERATOR QUICK ACTIONS',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 0.04,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.name,
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.surfaceContainerHigh,
          ),
          const SizedBox(height: 8),

          // Action 1: Issue Password Reset OTP
          _buildActionTile(
            context: context,
            icon: Icons.lock_reset,
            iconColor: AppColors.secondary,
            title: 'Issue Password Reset OTP',
            subtitle: 'Sends secure reset link via plant SMS & email',
            onTap: () {
              Navigator.of(context).pop();
              onResetPasswordOtp();
            },
          ),

          // Action 2: Assign Department Role
          _buildActionTile(
            context: context,
            icon: Icons.admin_panel_settings,
            iconColor: AppColors.onSurface,
            title: 'Assign Department Role',
            subtitle: 'Elevate shift lead or switch machinery line',
            onTap: () {
              Navigator.of(context).pop();
              onAssignRole();
            },
          ),

          // Action 3: Suspend Plant Credentials (Destructive) or Reactivate
          if (!isSuspended)
            _buildActionTile(
              context: context,
              icon: Icons.person_off,
              iconColor: AppColors.stitchError,
              title: 'Suspend Plant Credentials',
              titleColor: AppColors.stitchError,
              subtitle: 'Revoke turnstile NFC badge and SCADA console',
              subtitleColor: AppColors.onErrorContainer,
              highlightColor: AppColors.errorContainer.withValues(alpha: 0.4),
              onTap: () async {
                Navigator.of(context).pop();
                final result = await showGlobalConfirmationBottomSheet(
                  context,
                  title: 'Suspend Plant Credentials',
                  message:
                      'Revoke turnstile NFC badge and SCADA console access for ${user.name}? This will immediately bar the operator from factory floor turnstiles.',
                  auditTag: 'AUDIT #SEC-LOCKOUT',
                  confirmLabel: 'Suspend Credentials',
                  cancelLabel: 'Cancel',
                  severity: ConfirmationSeverity.danger,
                  icon: Icons.person_off,
                );

                if (result?.confirmed == true) {
                  onSuspendCredentials();
                }
              },
            )
          else if (onReactivate != null)
            _buildActionTile(
              context: context,
              icon: Icons.check_circle_outline,
              iconColor: AppColors.stitchSuccess,
              title: 'Reactivate Plant Credentials',
              titleColor: AppColors.stitchSuccess,
              subtitle: 'Restore turnstile NFC badge and workstation access',
              subtitleColor: AppColors.onSuccessContainer,
              highlightColor: AppColors.successContainer.withValues(alpha: 0.4),
              onTap: () {
                Navigator.of(context).pop();
                onReactivate!();
              },
            ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Color? titleColor,
    Color? subtitleColor,
    Color? highlightColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: highlightColor ?? AppColors.surfaceContainer,
        hoverColor: highlightColor ?? AppColors.surfaceContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 22, color: iconColor),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMd.copyWith(
                        color: titleColor ?? AppColors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodySm.copyWith(
                        color: subtitleColor ?? AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
