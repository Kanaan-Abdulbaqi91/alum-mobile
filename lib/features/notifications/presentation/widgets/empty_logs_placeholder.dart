import 'package:flutter/material.dart';
import '../../theme/notifications_theme.dart';

class EmptyLogsPlaceholder extends StatelessWidget {
  final VoidCallback onResetFilter;

  const EmptyLogsPlaceholder({
    super.key,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Circular Icon Container (48x48)
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: NotificationsTheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.filter_list_off,
                size: 24,
                color: NotificationsTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Headline
            Text(
              'No logs in this category',
              textAlign: TextAlign.center,
              style: NotificationsTheme.headlineSm(
                color: NotificationsTheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),

            // Description
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text(
                'All telemetry pipelines are green. Filter options can be reset to show all events.',
                textAlign: TextAlign.center,
                style: NotificationsTheme.bodySm(
                  color: NotificationsTheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // CTA Button
            Material(
              color: NotificationsTheme.primary,
              borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
              child: InkWell(
                borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
                onTap: onResetFilter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'View All Notifications',
                    style: NotificationsTheme.labelSm(
                      color: NotificationsTheme.onPrimary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
