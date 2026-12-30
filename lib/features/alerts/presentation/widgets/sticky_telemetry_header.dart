import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class StickyTelemetryHeader extends StatefulWidget {
  final DateTime lastSyncTime;
  final bool isSyncing;
  final bool isLiveFeedMuted;
  final VoidCallback onSyncTap;
  final VoidCallback onToggleLiveFeed;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;
  final bool hideTopAppBar;

  const StickyTelemetryHeader({
    super.key,
    required this.lastSyncTime,
    required this.isSyncing,
    required this.isLiveFeedMuted,
    required this.onSyncTap,
    required this.onToggleLiveFeed,
    required this.onSearchTap,
    required this.onNotificationsTap,
    this.hideTopAppBar = false,
  });

  @override
  State<StickyTelemetryHeader> createState() => _StickyTelemetryHeaderState();
}

class _StickyTelemetryHeaderState extends State<StickyTelemetryHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _formatRelativeSync() {
    final diff = DateTime.now().difference(widget.lastSyncTime);
    if (diff.inSeconds <= 5) return '2s ago';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Glassmorphic Pinned Top App Bar (omitted when AlbarPageLayout provides top header)
        if (!widget.hideTopAppBar)
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                color: AppColors.canvasLight.withValues(alpha: 0.85),
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    height: 64,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Color(0x0A000000),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Brand & Plant Info
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Alum Pro',
                                  style: AppTypography.headlineSm.copyWith(
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        // Right Action Buttons
                        Row(
                          children: [
                            IconButton(
                              onPressed: widget.onSearchTap,
                              icon: const Icon(
                                Icons.search,
                                size: 22,
                                color: AppColors.onSurfaceVariant,
                              ),
                              tooltip: 'Search',
                              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  onPressed: widget.onNotificationsTap,
                                  icon: const Icon(
                                    Icons.notifications_none_rounded,
                                    size: 22,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                  tooltip: 'System Notifications',
                                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.stitchSecondary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: AppColors.stitchPrimaryBlack,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Live Telemetry Sync Pill (Pull indicator visual)
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Center(
            child: InkWell(
              onTap: widget.onSyncTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    widget.isSyncing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.stitchSecondary,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.sync,
                            size: 15,
                            color: AppColors.stitchSecondary,
                          ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Telemetry Live Sync: ${_formatRelativeSync()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Operational Header: Title + Sound Sirens Horn Control
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pulseScale.value,
                              child: Opacity(
                                opacity: _pulseOpacity.value,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.stitchError,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Active Plant Alarms',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineMd.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Riyadh Industrial Extrusion & Anodizing',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: widget.onSearchTap,
                    icon: const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                    tooltip: 'Search',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                  const SizedBox(width: 4),
                  // Audio Live Feed Horn Toggle
                  InkWell(
                    onTap: widget.onToggleLiveFeed,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.isLiveFeedMuted
                                ? Icons.volume_off
                                : Icons.volume_up,
                            size: 18,
                            color: widget.isLiveFeedMuted
                                ? AppColors.outline
                                : AppColors.stitchSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            widget.isLiveFeedMuted ? 'Muted' : 'Live Feed',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
