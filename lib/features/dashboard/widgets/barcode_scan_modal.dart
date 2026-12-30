import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class BarcodeScanModal extends StatefulWidget {
  const BarcodeScanModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const BarcodeScanModal(),
    );
  }

  @override
  State<BarcodeScanModal> createState() => _BarcodeScanModalState();
}

class _BarcodeScanModalState extends State<BarcodeScanModal> {
  bool _isTorchOn = false;
  bool _isScanning = true;
  String? _scannedCode;

  void _simulateScan(String code) {
    setState(() {
      _isScanning = false;
      _scannedCode = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: AppColors.canvasDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Industrial Billet & SKU Scanner',
                      style: DashboardStyle.titleSmall(color: Colors.white),
                    ),
                    Text(
                      'Align barcode or DataMatrix within crosshairs',
                      style: DashboardStyle.labelCaption(color: AppColors.slate400),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    color: _isTorchOn ? AppColors.forgeAmber : Colors.white70,
                  ),
                  onPressed: () => setState(() => _isTorchOn = !_isTorchOn),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Viewfinder Container
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Simulated camera viewfinder preview
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.anodizedCyan.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 72,
                            color: AppColors.anodizedCyan.withValues(alpha: 0.8),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isScanning ? 'Targeting Extrusion Batch Tag...' : 'Item Identified!',
                            style: DashboardStyle.monoLabel(
                              color: _isScanning ? AppColors.anodizedCyan : AppColors.coldQuenchEmerald,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Scanning Laser line
                  if (_isScanning)
                    Positioned(
                      top: 100,
                      left: 20,
                      right: 20,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: AppColors.anodizedCyan,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.anodizedCyan.withValues(alpha: 0.8),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Simulated Quick SKU Triggers for instant testing
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QUICK TEST BARCODES:',
                  style: DashboardStyle.monoBadge(color: AppColors.slate400, fontSize: 10),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickScanChip(
                      code: 'ALB-SFH-001',
                      onTap: () => _simulateScan('ALB-SFH-001'),
                    ),
                    _QuickScanChip(
                      code: 'CS-FRM-AL-6M',
                      onTap: () => _simulateScan('CS-FRM-AL-6M'),
                    ),
                    _QuickScanChip(
                      code: 'FX-GLS-10MM',
                      onTap: () => _simulateScan('FX-GLS-10MM'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Action Confirmation
          if (_scannedCode != null) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerDark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.coldQuenchEmerald),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.coldQuenchEmerald, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Matched Profile Code', style: DashboardStyle.labelCaption(color: AppColors.slate400)),
                          Text(_scannedCode!, style: DashboardStyle.monoMetric(color: Colors.white, fontSize: 14)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.go('/inventory');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coldQuenchEmerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('View SKU'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _QuickScanChip extends StatelessWidget {
  final String code;
  final VoidCallback onTap;

  const _QuickScanChip({required this.code, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowDark,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.slate700),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            code,
            style: DashboardStyle.monoBadge(color: AppColors.anodizedCyan, fontSize: 11),
          ),
        ),
      ),
    );
  }
}
