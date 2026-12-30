import 'package:flutter/material.dart';
import '../../../../core/widgets/albar_app_bar.dart';

class RolesHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const RolesHeader({
    super.key,
    this.onSearchTap,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AlbarAppBar(
      onSearchTap: onSearchTap,
      onNotificationsTap: onNotificationTap,
      onProfileTap: onProfileTap,
    );
  }
}
