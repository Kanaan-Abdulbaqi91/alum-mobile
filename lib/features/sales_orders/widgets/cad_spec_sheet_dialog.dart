import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

class CadSpecSheetDialog extends StatefulWidget {
  final String title;
  final String code;
  final String? imageUrl;
  final String bayLocation;
  final double cutLength;
  final double unitWeight;
  final String alloySpec;
  final String? dimensions;

  const CadSpecSheetDialog({
    super.key,
    required this.title,
    required this.code,
    this.imageUrl,
    this.bayLocation = 'Bay B-04',
    this.cutLength = 6.00,
    this.unitWeight = 4.85,
    this.alloySpec = 'Alloy AA6063-T6 Structural Profile',
    this.dimensions = '65mm × 50mm · 2.0mm wall',
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String code,
    String? imageUrl,
    String bayLocation = 'Bay B-04',
    double cutLength = 6.00,
    double unitWeight = 4.85,
    String alloySpec = 'Alloy AA6063-T6 Structural Profile',
    String? dimensions,
  }) {
    HapticFeedback.lightImpact();
    return showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => CadSpecSheetDialog(
        title: title,
        code: code,
        imageUrl: imageUrl,
        bayLocation: bayLocation,
        cutLength: cutLength,
        unitWeight: unitWeight,
        alloySpec: alloySpec,
        dimensions: dimensions,
      ),
    );
  }

  @override
  State<CadSpecSheetDialog> createState() => _CadSpecSheetDialogState();
}

class _CadSpecSheetDialogState extends State<CadSpecSheetDialog> {
  final TransformationController _transController = TransformationController();

  @override
  void dispose() {
    _transController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        decoration: BoxDecoration(
          color: AppColors.canvasDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceContainerHighDark),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.electricCobalt.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'CAD SPEC SHEET',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.anodizedCyan,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.code,
                        style: AppTypography.labelMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.surfaceContainerHighDark),

            // Zoomable CAD Image Area
            Container(
              height: 240,
              color: const Color(0xFF060E20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  InteractiveViewer(
                    transformationController: _transController,
                    minScale: 1.0,
                    maxScale: 4.0,
                    clipBehavior: Clip.hardEdge,
                    child: Center(
                      child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                          ? Image.network(
                              widget.imageUrl!,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: progress.expectedTotalBytes != null
                                        ? progress.cumulativeBytesLoaded /
                                            progress.expectedTotalBytes!
                                        : null,
                                    strokeWidth: 2,
                                    color: AppColors.electricCobalt,
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) => _buildFallbackCad(),
                            )
                          : _buildFallbackCad(),
                    ),
                  ),

                  // Hint / Reset overlay
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.pinch,
                                  size: 14, color: Colors.white70),
                              const SizedBox(width: 4),
                              Text(
                                'Pinch to zoom',
                                style: AppTypography.labelSm.copyWith(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: _resetZoom,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.restart_alt,
                                size: 16, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.surfaceContainerHighDark),

            // Profile Metadata Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: AppTypography.headlineSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.alloySpec,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.slate400,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Engineering specs grid
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.surfaceContainerHighDark),
                    ),
                    child: Column(
                      children: [
                        _buildSpecRow(
                          'Dimensions',
                          widget.dimensions ?? '65mm × 50mm',
                          'Nominal Length',
                          '${widget.cutLength.toStringAsFixed(2)} m',
                        ),
                        const SizedBox(height: 8),
                        const Divider(
                            height: 1, color: AppColors.surfaceContainerHighDark),
                        const SizedBox(height: 8),
                        _buildSpecRow(
                          'Metric Density',
                          '${widget.unitWeight.toStringAsFixed(2)} kg/m',
                          'Warehouse Bay',
                          widget.bayLocation,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackCad() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.architecture,
              size: 56, color: AppColors.anodizedCyan.withValues(alpha: 0.8)),
          const SizedBox(height: 8),
          Text(
            'Structural Cross-Section Model',
            style: AppTypography.labelMd.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow(
      String label1, String val1, String label2, String val2) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label1.toUpperCase(),
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.slate400,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                val1,
                style: AppTypography.bodySm.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label2.toUpperCase(),
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.slate400,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                val2,
                style: AppTypography.bodySm.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
