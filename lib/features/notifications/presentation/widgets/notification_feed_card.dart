import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/plant_notification_model.dart';
import '../../theme/notifications_theme.dart';

class NotificationFeedCard extends StatelessWidget {
  final PlantNotificationModel item;
  final ValueChanged<PlantNotificationModel> onActionTap;
  final ValueChanged<String>? onCardTap;

  const NotificationFeedCard({
    super.key,
    required this.item,
    required this.onActionTap,
    this.onCardTap,
  });

  Color _indicatorColor() {
    switch (item.severity) {
      case NotificationSeverity.critical:
        return NotificationsTheme.criticalError;
      case NotificationSeverity.warning:
        return NotificationsTheme.warning;
      case NotificationSeverity.info:
        return NotificationsTheme.secondary;
      case NotificationSeverity.success:
        return NotificationsTheme.success;
      case NotificationSeverity.security:
        return NotificationsTheme.securitySlate;
      case NotificationSeverity.system:
        return NotificationsTheme.secondaryFixedDim;
    }
  }

  Color _iconContainerBg() {
    if (item.severity == NotificationSeverity.critical) {
      return NotificationsTheme.errorContainer;
    }
    return NotificationsTheme.surfaceContainer;
  }

  Color _iconColor() {
    switch (item.severity) {
      case NotificationSeverity.critical:
        return NotificationsTheme.criticalError;
      case NotificationSeverity.warning:
        return NotificationsTheme.warning;
      case NotificationSeverity.info:
        return NotificationsTheme.secondary;
      case NotificationSeverity.success:
        return NotificationsTheme.success;
      case NotificationSeverity.security:
        return NotificationsTheme.onSurfaceVariant;
      case NotificationSeverity.system:
        return NotificationsTheme.secondary;
    }
  }

  IconData _iconData() {
    final nType = item.notificationType?.toLowerCase();
    if (nType == 'sales_order_updated') {
      return Icons.edit_notifications_outlined;
    }
    if (nType != null && nType.contains('inventory_adjustment')) {
      return Icons.tune_rounded;
    }
    switch (item.severity) {
      case NotificationSeverity.critical:
        return Icons.warning_rounded;
      case NotificationSeverity.warning:
        return Icons.credit_card_off_outlined;
      case NotificationSeverity.info:
        return Icons.inventory_2_outlined;
      case NotificationSeverity.success:
        return Icons.verified_outlined;
      case NotificationSeverity.security:
        return Icons.security_outlined;
      case NotificationSeverity.system:
        return Icons.cloud_done_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stripeColor = _indicatorColor();
    final iconBg = _iconContainerBg();
    final iconColor = _iconColor();
    final icon = _iconData();

    // Opacity: 0.75 when read, 1.0 when unread
    final cardOpacity = item.isRead ? 0.75 : 1.0;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: cardOpacity,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: NotificationsTheme.cardDecoration(
          background: NotificationsTheme.surfaceContainerLowest,
          borderColor: NotificationsTheme.borderHairline,
          radius: NotificationsTheme.radiusCard,
          isRead: item.isRead,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (onCardTap != null) {
              onCardTap!(item.id);
            }
          },
          child: Stack(
            children: [
              // Left Severity Indicator Stripe (6px wide)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 6,
                child: Container(color: stripeColor),
              ),

              // Card Content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Header Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon Container (28x28 with 8px radius)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: BorderRadius.circular(
                              NotificationsTheme.radiusCard,
                            ),
                          ),
                          child: Icon(icon, size: 18, color: iconColor),
                        ),
                        const SizedBox(width: 10),

                        // Title Block
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: NotificationsTheme.headlineSm(
                                  color: NotificationsTheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                item.subTag,
                                style: NotificationsTheme.labelSm(
                                  color: item.severity == NotificationSeverity.critical
                                      ? NotificationsTheme.criticalError
                                      : (item.severity == NotificationSeverity.warning
                                          ? NotificationsTheme.warning
                                          : (item.severity == NotificationSeverity.success
                                              ? NotificationsTheme.success
                                              : (item.severity == NotificationSeverity.info
                                                  ? NotificationsTheme.secondary
                                                  : NotificationsTheme.onSurfaceVariant))),
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Timestamp Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: NotificationsTheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(
                              NotificationsTheme.radiusMicro,
                            ),
                          ),
                          child: Text(
                            item.relativeTime,
                            style: NotificationsTheme.labelSm(
                              color: NotificationsTheme.onSurfaceVariant,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Body Narrative
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: Text(
                        item.body,
                        style: NotificationsTheme.bodyMd(
                          color: NotificationsTheme.onSurface,
                        ),
                      ),
                    ),

                    // Action Footer Row
                    _buildFooterRow(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterRow(BuildContext context) {
    Widget? leftAction;

    switch (item.actionType) {
      case NotificationActionType.viewTelemetry:
        leftAction = Material(
          color: NotificationsTheme.primary,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
          child: InkWell(
            borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
            onTap: () {
              HapticFeedback.lightImpact();
              onActionTap(item);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.show_chart,
                    size: 16,
                    color: NotificationsTheme.onPrimary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.actionLabel ?? 'View Line Telemetry',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NotificationsTheme.labelSm(
                        color: NotificationsTheme.onPrimary,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        break;

      case NotificationActionType.reviewSo:
        leftAction = Material(
          color: NotificationsTheme.surfaceContainer,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
          child: InkWell(
            borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
            onTap: () {
              HapticFeedback.lightImpact();
              onActionTap(item);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fact_check_outlined,
                    size: 16,
                    color: NotificationsTheme.onSurface,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.actionLabel ?? 'Review SO',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NotificationsTheme.labelSm(
                        color: NotificationsTheme.onSurface,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        break;

      case NotificationActionType.triggerPr:
        leftAction = Material(
          color: NotificationsTheme.secondary,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
          child: InkWell(
            borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
            onTap: () {
              HapticFeedback.lightImpact();
              onActionTap(item);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.shopping_cart_checkout,
                    size: 16,
                    color: NotificationsTheme.onSecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.actionLabel ?? 'Trigger PR',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NotificationsTheme.labelSm(
                        color: NotificationsTheme.onSecondary,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        break;

      case NotificationActionType.reviewInventoryAdjustment:
        leftAction = Material(
          color: NotificationsTheme.surfaceContainer,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
          child: InkWell(
            borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
            onTap: () {
              HapticFeedback.lightImpact();
              onActionTap(item);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: NotificationsTheme.onSurface,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.actionLabel ?? 'View Adjustments',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NotificationsTheme.labelSm(
                        color: NotificationsTheme.onSurface,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        break;

      case NotificationActionType.none:
        if (item.statusTag != null &&
            item.severity == NotificationSeverity.success) {
          leftAction = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.task_alt,
                size: 16,
                color: NotificationsTheme.success,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  item.statusTag!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NotificationsTheme.labelSm(
                    color: NotificationsTheme.success,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        } else if (item.metaKey != null && item.metaValue != null) {
          leftAction = Text(
            '${item.metaKey}: ${item.metaValue}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NotificationsTheme.labelSm(
              color: NotificationsTheme.onSurfaceVariant,
              weight: FontWeight.w500,
            ),
          );
        }
        break;
    }

    // Right Side Metadata / Status Tag
    Widget? rightTag;

    if (item.yieldMetric != null) {
      rightTag = Text(
        item.yieldMetric!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: NotificationsTheme.labelSm(
          color: NotificationsTheme.onSurfaceVariant,
          weight: FontWeight.w700,
        ),
      );
    } else if (item.statusTag != null &&
        item.severity != NotificationSeverity.success) {
      final isReplica = item.statusTag == 'Replica In Sync';
      rightTag = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: NotificationsTheme.surfaceContainer,
          borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
        ),
        child: Text(
          item.statusTag!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NotificationsTheme.labelSm(
            color: isReplica
                ? NotificationsTheme.success
                : NotificationsTheme.onSurfaceVariant,
            weight: FontWeight.w600,
          ),
        ),
      );
    } else if (item.metaKey != null &&
        item.metaValue != null &&
        item.actionType != NotificationActionType.none) {
      rightTag = Text(
        '${item.metaKey}: ${item.metaValue}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: NotificationsTheme.labelSm(
          color: NotificationsTheme.onSurfaceVariant,
          weight: FontWeight.w500,
        ),
      );
    }

    final footerChildren = <Widget>[];
    if (leftAction != null) footerChildren.add(leftAction);
    if (rightTag != null) footerChildren.add(rightTag);

    if (footerChildren.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: footerChildren,
      ),
    );
  }
}
