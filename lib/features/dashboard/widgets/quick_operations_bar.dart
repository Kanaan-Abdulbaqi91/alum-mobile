import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class QuickOperationsBar extends StatelessWidget {
  final VoidCallback onScanBarcode;
  final VoidCallback onNewOrder;
  final VoidCallback onReplenishPo;
  final VoidCallback onReports;

  const QuickOperationsBar({
    super.key,
    required this.onScanBarcode,
    required this.onNewOrder,
    required this.onReplenishPo,
    required this.onReports,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.qr_code_scanner_rounded,
                  iconColor: AppColors.stitchPrimary,
                  iconBg: AppColors.slate100,
                  title: 'Scan Barcode',
                  subtitle: 'Lookup Profile',
                  onTap: onScanBarcode,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.add_shopping_cart_rounded,
                  iconColor: AppColors.stitchSecondary,
                  iconBg: AppColors.surfaceContainerLow,
                  title: '+ New Order',
                  subtitle: 'Sales Wizard',
                  onTap: onNewOrder,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.post_add_rounded,
                  iconColor: AppColors.forgeAmber,
                  iconBg: AppColors.amberBg,
                  title: '+ Replenish PO',
                  subtitle: 'Draft Restock',
                  onTap: onReplenishPo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.analytics_outlined,
                  iconColor: AppColors.anodizedCyan,
                  iconBg: const Color(0xFFF0F9FF),
                  title: 'Reports / Logs',
                  subtitle: 'Telemetry Export',
                  onTap: onReports,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: DashboardStyle.cardDecoration(
            background: AppColors.surfaceContainerLowest,
            borderColor: DashboardStyle.cardOutline,
            radius: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: widget.iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(widget.icon, color: widget.iconColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: DashboardStyle.titleSmall(color: AppColors.slate900).copyWith(fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: DashboardStyle.labelCaption(color: AppColors.slate500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
