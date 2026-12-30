import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../models/security_role.dart';

class RoleCard extends StatelessWidget {
  final SecurityRole role;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final Function(CapabilityType type) onToggleCapability;
  final VoidCallback onViewAssignees;

  const RoleCard({
    super.key,
    required this.role,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onToggleCapability,
    required this.onViewAssignees,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest, // #FFFFFF
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clickable Header & Summary
            InkWell(
              onTap: onToggleExpand,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Icon Box (40x40)
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: role.iconBgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            role.iconData,
                            size: 22,
                            color: role.iconColor,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Title, Tier Badge, Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      role.name,
                                      style: AppTypography.headlineSm.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: role.classification.badgeBgColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      role.classification.label.toUpperCase(),
                                      style: AppTypography.labelSm.copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: role.classification.badgeTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${role.scopeDescription} · ${role.memberCount} Active Members',
                                style: AppTypography.bodySm.copyWith(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Animated Chevron Indicator
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.expand_more,
                            size: 20,
                            color: AppColors.outline,
                          ),
                        ),
                      ],
                    ),

                    // Compact Privilege Preview Tags
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: role.previewTags.map((tag) {
                        final isHighlighted = role.highlightedTags.contains(tag);
                        final isMoreTag = tag.startsWith('+');

                        Color bg = const Color(0xFFF3F3FA);
                        Color text = AppColors.onSurface;

                        if (isHighlighted) {
                          bg = const Color(0x1ABA1A1A);
                          text = AppColors.industrialRose;
                        } else if (isMoreTag) {
                          bg = const Color(0xFFD3E4FE);
                          text = AppColors.electricCobalt;
                        }

                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tag,
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 11,
                              fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w500,
                              color: text,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Expandable Granular Detail View
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              child: isExpanded
                  ? _buildExpandedDetails(context)
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedDetails(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: AppColors.surfaceContainer),
          const SizedBox(height: 12),

          // 1. GRANTED AUTHORIZATIONS Checklist Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3FA), // bg-surface-container-low
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GRANTED AUTHORIZATIONS',
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.04,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ...role.grantedAuthorizations.map((auth) {
                  final isAlert = auth.isWarning || auth.isCritical;
                  final iconColor = isAlert ? AppColors.industrialRose : AppColors.coldQuenchEmerald;
                  final iconData = auth.isCritical
                      ? Icons.security
                      : auth.isWarning
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          iconData,
                          size: 16,
                          color: iconColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            auth.description,
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 12,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Interactive MODULE CAPABILITIES Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'MODULE CAPABILITIES',
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.04,
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Tap to audit scope',
                style: AppTypography.labelSm.copyWith(
                  fontSize: 11,
                  color: AppColors.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: CapabilityType.values.map((type) {
              final scope = role.capabilities[type] ??
                  CapabilityScope(
                    type: type,
                    label: 'Locked',
                    isGranted: false,
                    isLocked: true,
                  );

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildCapabilityPill(type, scope),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 3. Card Audit Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  role.requiresFido2 ? 'Requires Hardware FIDO2 2FA' : role.auditNote,
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 11,
                    fontWeight: role.requiresFido2 ? FontWeight.w600 : FontWeight.w400,
                    color: role.requiresFido2 ? AppColors.industrialRose : AppColors.outline,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onViewAssignees,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View ${role.memberCount} Assignees',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.electricCobalt,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward,
                        size: 14,
                        color: AppColors.electricCobalt,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapabilityPill(CapabilityType type, CapabilityScope scope) {
    Color bg;
    Color titleColor;
    Color subLabelColor;

    if (scope.isGranted) {
      if (scope.isCritical || role.classification == SecurityClassification.critical) {
        bg = AppColors.stitchPrimaryBlack;
        titleColor = Colors.white;
        subLabelColor = Colors.white.withValues(alpha: 0.85);
      } else {
        bg = AppColors.electricCobalt;
        titleColor = Colors.white;
        subLabelColor = Colors.white.withValues(alpha: 0.85);
      }
    } else {
      bg = const Color(0xFFE5EEFF);
      titleColor = AppColors.onSurfaceVariant;
      subLabelColor = AppColors.outline;
    }

    return InkWell(
      onTap: () => onToggleCapability(type),
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              type.title,
              style: AppTypography.labelSm.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              scope.label.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.2,
                color: subLabelColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
