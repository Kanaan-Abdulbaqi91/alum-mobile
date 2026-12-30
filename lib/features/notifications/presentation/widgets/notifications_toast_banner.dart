import 'package:flutter/material.dart';
import '../../theme/notifications_theme.dart';

class NotificationsToastBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  const NotificationsToastBanner({
    super.key,
    required this.message,
    this.isError = false,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 76,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isError
                ? NotificationsTheme.criticalError
                : NotificationsTheme.primary,
            borderRadius: BorderRadius.circular(NotificationsTheme.radiusCard),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                size: 18,
                color: NotificationsTheme.onPrimary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: NotificationsTheme.labelSm(
                    color: NotificationsTheme.onPrimary,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onDismiss,
                child: const Icon(
                  Icons.close,
                  size: 16,
                  color: NotificationsTheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
