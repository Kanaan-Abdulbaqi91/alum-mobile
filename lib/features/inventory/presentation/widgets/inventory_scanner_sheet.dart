import 'package:flutter/material.dart';
import '../../theme/inventory_theme.dart';

class InventoryScannerSheet extends StatefulWidget {
  final void Function(String scannedCode) onCodeDetected;

  const InventoryScannerSheet({
    super.key,
    required this.onCodeDetected,
  });

  static Future<void> show(
    BuildContext context, {
    required void Function(String scannedCode) onCodeDetected,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InventoryScannerSheet(onCodeDetected: onCodeDetected),
    );
  }

  @override
  State<InventoryScannerSheet> createState() => _InventoryScannerSheetState();
}

class _InventoryScannerSheetState extends State<InventoryScannerSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserController;
  late Animation<double> _laserAnimation;

  bool _isTorchOn = false;
  bool _isFrontCamera = false;
  final TextEditingController _manualController = TextEditingController();

  final List<String> _quickSamples = [
    'LOT #BLT-24-9041',
    'LOT #THB-8820',
    'BAY A-12',
    'BAY C-04',
    '6063',
    'RAL 9016',
    'KLIL-2001-M',
  ];

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.1, end: 0.9).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _laserController.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _applyCode(String code) {
    if (code.trim().isEmpty) return;
    widget.onCodeDetected(code.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82 + bottomInset,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A), // Deep industrial slate backdrop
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
          const SizedBox(height: 14),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan Barcode / QR Tag',
                        style: InventoryTheme.headlineSm(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Aim camera at SKU Barcode or Yard Bin QR Tag',
                        style: InventoryTheme.labelSm(color: Colors.white70),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: _isTorchOn ? InventoryTheme.warning : Colors.white70,
                      ),
                      onPressed: () => setState(() => _isTorchOn = !_isTorchOn),
                      tooltip: 'Toggle Flash',
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.flip_camera_ios_outlined,
                        color: _isFrontCamera ? InventoryTheme.anodizedCyan : Colors.white70,
                      ),
                      onPressed: () => setState(() => _isFrontCamera = !_isFrontCamera),
                      tooltip: 'Flip Camera',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Viewfinder Container with laser animation
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Camera viewfinder screen simulation
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF060E20),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: InventoryTheme.anodizedCyan.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Subtle grid pattern
                        Positioned.fill(
                          child: Opacity(
                            opacity: 0.08,
                            child: CustomPaint(
                              painter: _GridPainter(),
                            ),
                          ),
                        ),

                        // Center reticle
                        Center(
                          child: Container(
                            width: 240,
                            height: 180,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white12,
                                width: 1,
                              ),
                            ),
                          ),
                        ),

                        // Animated Laser Line
                        AnimatedBuilder(
                          animation: _laserAnimation,
                          builder: (context, child) {
                            return Align(
                              alignment: Alignment(0, (_laserAnimation.value * 2) - 1),
                              child: Container(
                                width: 230,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: InventoryTheme.anodizedCyan,
                                  boxShadow: [
                                    BoxShadow(
                                      color: InventoryTheme.anodizedCyan.withValues(alpha: 0.8),
                                      blurRadius: 10,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        // Stitch Blue Corner Brackets
                        const Positioned(
                          top: 40,
                          left: 40,
                          child: _CornerBracket(isTop: true, isLeft: true),
                        ),
                        const Positioned(
                          top: 40,
                          right: 40,
                          child: _CornerBracket(isTop: true, isLeft: false),
                        ),
                        const Positioned(
                          bottom: 40,
                          left: 40,
                          child: _CornerBracket(isTop: false, isLeft: true),
                        ),
                        const Positioned(
                          bottom: 40,
                          right: 40,
                          child: _CornerBracket(isTop: false, isLeft: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Manual Entry Box
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TextField(
                      controller: _manualController,
                      style: InventoryTheme.bodyMd(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Or enter code manually...',
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: _applyCode,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: InventoryTheme.secondary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: () => _applyCode(_manualController.text),
                    child: Text('APPLY', style: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Quick Test Samples Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'QUICK TEST SAMPLES (STAGING / DEV):',
                style: InventoryTheme.labelSm(color: Colors.white54, weight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _quickSamples.length,
              itemBuilder: (context, index) {
                final sample = _quickSamples[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ActionChip(
                    label: Text(sample),
                    labelStyle: InventoryTheme.labelSm(color: Colors.white, weight: FontWeight.w600),
                    backgroundColor: const Color(0xFF334155),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    onPressed: () => _applyCode(sample),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 20 + MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final bool isTop;
  final bool isLeft;

  const _CornerBracket({required this.isTop, required this.isLeft});

  @override
  Widget build(BuildContext context) {
    const size = 20.0;
    const thickness = 3.0;
    const color = InventoryTheme.anodizedCyan;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Horizontal line
          Positioned(
            top: isTop ? 0 : null,
            bottom: isTop ? null : 0,
            left: isLeft ? 0 : null,
            right: isLeft ? null : 0,
            child: Container(
              width: size,
              height: thickness,
              color: color,
            ),
          ),
          // Vertical line
          Positioned(
            top: isTop ? 0 : null,
            bottom: isTop ? null : 0,
            left: isLeft ? 0 : null,
            right: isLeft ? null : 0,
            child: Container(
              width: thickness,
              height: size,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1;

    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
