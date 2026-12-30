import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class FloatingActionDock extends StatefulWidget {
  final VoidCallback onScan;
  final VoidCallback onNewOrder;

  const FloatingActionDock({
    super.key,
    required this.onScan,
    required this.onNewOrder,
  });

  @override
  State<FloatingActionDock> createState() => _FloatingActionDockState();
}

class _FloatingActionDockState extends State<FloatingActionDock> {
  bool _isScanPressed = false;
  bool _isOrderPressed = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          // Left Action Button: Scan Item (High-contrast Primary Dark Slate)
          Expanded(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isScanPressed = true),
              onTapUp: (_) => setState(() => _isScanPressed = false),
              onTapCancel: () => setState(() => _isScanPressed = false),
              onTap: widget.onScan,
              child: AnimatedScale(
                scale: _isScanPressed ? 0.95 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.stitchPrimary,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: const Color(0x33FFFFFF), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.stitchPrimary.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Scan Item',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Right Action Button: New Order (Electric Cobalt)
          Expanded(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isOrderPressed = true),
              onTapUp: (_) => setState(() => _isOrderPressed = false),
              onTapCancel: () => setState(() => _isOrderPressed = false),
              onTap: widget.onNewOrder,
              child: AnimatedScale(
                scale: _isOrderPressed ? 0.95 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.stitchSecondary,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: const Color(0x33FFFFFF), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.stitchSecondary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_shopping_cart_rounded,
                        color: AppColors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'New Order',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
