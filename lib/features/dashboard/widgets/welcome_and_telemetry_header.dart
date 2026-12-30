import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class WelcomeAndTelemetryHeader extends StatefulWidget {
  final String userName;
  final DateTime lastSyncTime;
  final bool isRefreshing;
  final VoidCallback onRefresh;

  const WelcomeAndTelemetryHeader({
    super.key,
    required this.userName,
    required this.lastSyncTime,
    required this.isRefreshing,
    required this.onRefresh,
  });

  @override
  State<WelcomeAndTelemetryHeader> createState() => _WelcomeAndTelemetryHeaderState();
}

class _WelcomeAndTelemetryHeaderState extends State<WelcomeAndTelemetryHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final utcTimeStr = DateFormat('HH:mm').format(widget.lastSyncTime.toUtc());
    final firstName = widget.userName.split(' ').first;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting & Subtitle
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, $firstName',
                      style: DashboardStyle.titleLarge(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Here is your operational snapshot today across active stores, orders & conversion funnels.',
                      style: DashboardStyle.bodySmall(color: AppColors.slate500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Live Telemetry Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(9999),
              border: Border.all(color: DashboardStyle.cardOutline, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated Pulsing Green Indicator
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.coldQuenchEmerald.withValues(alpha: _pulseAnimation.value),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.coldQuenchEmerald.withValues(alpha: _pulseAnimation.value * 0.6),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),

                // Live Sync UTC Timestamp (wrapped in LTR isolate)
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'LIVE SYNC: $utcTimeStr UTC',
                    style: DashboardStyle.monoBadge(
                      color: AppColors.slate700,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Manual refresh button with rotation animation
                GestureDetector(
                  onTap: widget.isRefreshing ? null : widget.onRefresh,
                  child: widget.isRefreshing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.stitchSecondary),
                          ),
                        )
                      : const Icon(
                          Icons.sync_rounded,
                          size: 16,
                          color: AppColors.stitchSecondary,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
