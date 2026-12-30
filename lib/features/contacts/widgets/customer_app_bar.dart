import 'package:flutter/material.dart';
import '../../../core/widgets/albar_app_bar.dart';

class CustomerAppBar extends StatelessWidget {
  final VoidCallback onSearchTap;
  final VoidCallback? onAvatarTap;

  const CustomerAppBar({
    super.key,
    required this.onSearchTap,
    this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    return AlbarAppBar(
      moduleTag: 'Commercial',
      onSearchTap: onSearchTap,
      onProfileTap: onAvatarTap,
    );
  }
}
