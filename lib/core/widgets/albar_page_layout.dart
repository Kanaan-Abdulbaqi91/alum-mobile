import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';
import 'albar_app_bar.dart';

/// Unified Page Layout Container for all AlBar screens.
///
/// Provides:
/// - Pinned [AlbarAppBar] header at the top
/// - Optional pinned [subHeader] slot for segmented tabs, search ribbons, filter chips
/// - Middle content area with configurable [scrollable], [padding], and built-in [onRefresh]
/// - Optional sticky [bottomBar] pinned above device navigation
class AlbarPageLayout extends ConsumerWidget {
  // Header Customization
  final String? brandTitle;
  final String? brandBadge;
  final String? moduleTag;
  final String? plantName;
  final String? title;
  final String? searchTooltip;
  final bool? showBackButton;
  final VoidCallback? onBackTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onPlantTap;
  final bool showBottomBorder;
  final Widget? customHeaderAction;

  // Middle Layout Slots
  final Widget? subHeader;
  final Widget body;
  final bool scrollable;
  final EdgeInsetsGeometry padding;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;

  // Bottom Slot
  final Widget? bottomBar;
  final Color? backgroundColor;

  const AlbarPageLayout({
    super.key,
    this.brandTitle,
    this.brandBadge,
    this.moduleTag,
    this.plantName,
    this.title,
    this.searchTooltip,
    this.showBackButton,
    this.onBackTap,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onPlantTap,
    this.showBottomBorder = true,
    this.customHeaderAction,
    this.subHeader,
    required this.body,
    this.scrollable = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.onRefresh,
    this.scrollController,
    this.physics,
    this.bottomBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget content = body;

    if (scrollable) {
      content = SingleChildScrollView(
        controller: scrollController,
        physics: physics ??
            const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: padding,
        child: content,
      );
    }

    if (onRefresh != null) {
      content = RefreshIndicator(
        onRefresh: onRefresh!,
        color: AppColors.brandCobalt,
        backgroundColor: AppColors.surfaceContainerLowest,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.surface,
      body: Column(
        children: [
          // Unified AlBar Header (Pinned at Top)
          AlbarAppBar(
            brandTitle: brandTitle,
            brandBadge: brandBadge,
            moduleTag: moduleTag,
            plantName: plantName,
            title: title,
            showBackButton: showBackButton,
            onBackTap: onBackTap,
            onSearchTap: onSearchTap,
            onNotificationsTap: onNotificationsTap,
            onProfileTap: onProfileTap,
            onPlantTap: onPlantTap,
            showBottomBorder: showBottomBorder,
            searchTooltip: searchTooltip,
            customAction: customHeaderAction,
          ),

          // Pinned Sub-Header Slot (Tabs, Command Bar, Filter Ribbon)
          if (subHeader != null) subHeader!,

          // Middle Content Body
          Expanded(child: content),

          // Optional Sticky Bottom Bar (Submit Strip, Shift Footer)
          if (bottomBar != null)
            SafeArea(
              top: false,
              child: bottomBar!,
            ),
        ],
      ),
    );
  }
}
