import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class LiveClockBadge extends StatefulWidget {
  final String timezone;

  const LiveClockBadge({
    super.key,
    required this.timezone,
  });

  @override
  State<LiveClockBadge> createState() => _LiveClockBadgeState();
}

class _LiveClockBadgeState extends State<LiveClockBadge> {
  Timer? _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = _getTimeForTimezone(widget.timezone);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = _getTimeForTimezone(widget.timezone);
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant LiveClockBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timezone != widget.timezone) {
      _currentTime = _getTimeForTimezone(widget.timezone);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime _getTimeForTimezone(String tz) {
    final nowUtc = DateTime.now().toUtc();
    int offsetHours = 3;
    if (tz.contains('+4')) {
      offsetHours = 4;
    } else if (tz.contains('+2')) {
      offsetHours = 2;
    } else if (tz.contains('+0') || tz == 'UTC') {
      offsetHours = 0;
    } else if (tz.contains('+3')) {
      offsetHours = 3;
    }

    return nowUtc.add(Duration(hours: offsetHours));
  }

  @override
  Widget build(BuildContext context) {
    final h = _currentTime.hour.toString().padLeft(2, '0');
    final m = _currentTime.minute.toString().padLeft(2, '0');
    final s = _currentTime.second.toString().padLeft(2, '0');
    final formatted = '$h:$m:$s';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        formatted,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.brandPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
