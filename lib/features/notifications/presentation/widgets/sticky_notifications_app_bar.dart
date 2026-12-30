import 'package:flutter/material.dart';
import '../../../../core/widgets/albar_app_bar.dart';
import '../../theme/notifications_theme.dart';

class StickyNotificationsAppBar extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final bool isSearchActive;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onSearchClose;
  final TextEditingController? searchController;

  const StickyNotificationsAppBar({
    super.key,
    required this.unreadCount,
    required this.onSearchTap,
    required this.onNotificationsTap,
    required this.onProfileTap,
    this.isSearchActive = false,
    this.onSearchChanged,
    this.onSearchClose,
    this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AlbarAppBar(
          brandTitle: 'Alum Pro',
          moduleTag: 'Alerts',
          showBackButton: false,
          unreadCount: unreadCount,
          onNotificationsTap: onNotificationsTap,
          onProfileTap: onProfileTap,
        ),
        if (isSearchActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: NotificationsTheme.canvasBase,
              border: Border(
                bottom: BorderSide(
                  color: NotificationsTheme.borderHairline,
                  width: 1,
                ),
              ),
            ),
            child: TextField(
              controller: searchController,
              autofocus: true,
              onChanged: onSearchChanged,
              style: NotificationsTheme.bodyMd(
                color: NotificationsTheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Search audit logs, tags (#40921, SKU, IP)...',
                hintStyle: NotificationsTheme.bodySm(
                  color: NotificationsTheme.outline,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 18,
                  color: NotificationsTheme.outline,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  color: NotificationsTheme.onSurfaceVariant,
                  onPressed: onSearchClose,
                ),
                filled: true,
                fillColor: NotificationsTheme.surfaceContainerLowest,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    NotificationsTheme.radiusMicro,
                  ),
                  borderSide: const BorderSide(
                    color: NotificationsTheme.borderHairline,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    NotificationsTheme.radiusMicro,
                  ),
                  borderSide: const BorderSide(
                    color: NotificationsTheme.borderHairline,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    NotificationsTheme.radiusMicro,
                  ),
                  borderSide: const BorderSide(
                    color: NotificationsTheme.secondary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
