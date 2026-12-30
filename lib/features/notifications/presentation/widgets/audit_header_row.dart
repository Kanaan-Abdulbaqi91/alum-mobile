import 'package:flutter/material.dart';
import '../../theme/notifications_theme.dart';

class AuditHeaderRow extends StatelessWidget {
  final bool isMarkingAllRead;
  final bool isAllMarkedRead;
  final VoidCallback onMarkAllRead;
  final VoidCallback? onSearchTap;

  const AuditHeaderRow({
    super.key,
    required this.isMarkingAllRead,
    required this.isAllMarkedRead,
    required this.onMarkAllRead,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Sub-caption & Headline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AUDIT & LOGS',
                  style: NotificationsTheme.labelSm(
                    color: NotificationsTheme.onSurfaceVariant,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Notifications',
                  style: NotificationsTheme.headlineLgMobile(
                    color: NotificationsTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),

          // Right: In-Page Search and Mark All Read CTA Button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onSearchTap != null) ...[
                Material(
                  color: NotificationsTheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(NotificationsTheme.radiusCard),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(NotificationsTheme.radiusCard),
                    onTap: onSearchTap,
                    child: const SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        Icons.search,
                        size: 18,
                        color: NotificationsTheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: isAllMarkedRead
                    ? Container(
                        key: const ValueKey('completed'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: NotificationsTheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(NotificationsTheme.radiusCard),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check,
                              size: 16,
                              color: NotificationsTheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Completed',
                              style: NotificationsTheme.labelSm(
                                color: NotificationsTheme.onSurfaceVariant,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Material(
                        key: const ValueKey('active'),
                        color: NotificationsTheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(NotificationsTheme.radiusCard),
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(NotificationsTheme.radiusCard),
                          onTap: isMarkingAllRead ? null : onMarkAllRead,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isMarkingAllRead)
                                  const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        NotificationsTheme.secondary,
                                      ),
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.done_all,
                                    size: 16,
                                    color: NotificationsTheme.secondary,
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  'Mark All Read',
                                  style: NotificationsTheme.labelSm(
                                    color: NotificationsTheme.secondary,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
