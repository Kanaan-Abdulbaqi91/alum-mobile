import 'package:flutter/material.dart';
import '../../theme/notifications_theme.dart';

class LiveTelemetryStatusBar extends StatefulWidget {
  final int unresolvedCount;
  final bool isLive;

  const LiveTelemetryStatusBar({
    super.key,
    required this.unresolvedCount,
    this.isLive = true,
  });

  @override
  State<LiveTelemetryStatusBar> createState() => _LiveTelemetryStatusBarState();
}

class _LiveTelemetryStatusBarState extends State<LiveTelemetryStatusBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pingController;
  late final Animation<double> _pingScale;
  late final Animation<double> _pingOpacity;

  @override
  void initState() {
    super.initState();
    _pingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _pingScale = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
    _pingOpacity = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _pingController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasUnresolved = widget.unresolvedCount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            // Left: Active Feed & Unresolved Badge
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'Active Feed:',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NotificationsTheme.labelSm(
                      color: NotificationsTheme.onSurfaceVariant,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: hasUnresolved
                        ? NotificationsTheme.errorContainer
                        : NotificationsTheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(NotificationsTheme.radiusMicro),
                  ),
                  child: Text(
                    '${widget.unresolvedCount} Unresolved',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NotificationsTheme.labelSm(
                      color: hasUnresolved
                          ? NotificationsTheme.onErrorContainer
                          : NotificationsTheme.onSurfaceVariant,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            // Right: Pulsing Emerald Dot & Telemetry Live Label
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (widget.isLive)
                        AnimatedBuilder(
                          animation: _pingController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _pingScale.value,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: NotificationsTheme.success.withValues(
                                    alpha: _pingOpacity.value,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isLive
                              ? NotificationsTheme.success
                              : NotificationsTheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.isLive ? 'Telemetry Live' : 'Telemetry Standby',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NotificationsTheme.labelSm(
                      color: NotificationsTheme.onSurfaceVariant,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
