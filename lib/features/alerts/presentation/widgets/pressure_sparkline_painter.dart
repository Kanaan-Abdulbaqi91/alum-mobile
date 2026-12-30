import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PressureSparklineWidget extends StatelessWidget {
  final double width;
  final double height;
  final Color strokeColor;
  final Color thresholdColor;

  const PressureSparklineWidget({
    super.key,
    this.width = 120,
    this.height = 28,
    this.strokeColor = AppColors.stitchError,
    this.thresholdColor = AppColors.outline,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _PressureSparklinePainter(
          strokeColor: strokeColor,
          thresholdColor: thresholdColor,
        ),
      ),
    );
  }
}

class _PressureSparklinePainter extends CustomPainter {
  final Color strokeColor;
  final Color thresholdColor;

  _PressureSparklinePainter({
    required this.strokeColor,
    required this.thresholdColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 120.0;
    final scaleY = size.height / 28.0;

    // Draw dashed threshold line at y = 12
    final dashPaint = Paint()
      ..color = thresholdColor
      ..strokeWidth = 0.75
      ..style = PaintingStyle.stroke;

    const dashWidth = 2.0;
    const dashSpace = 2.0;
    final yThreshold = 12.0 * scaleY;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, yThreshold),
        Offset((startX + dashWidth).clamp(0, size.width), yThreshold),
        dashPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Draw Pressure Drop Curve: M0 6 L25 7 L45 8 L65 7 L80 18 L95 24 L120 25
    final pathPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(0 * scaleX, 6 * scaleY);
    path.lineTo(25 * scaleX, 7 * scaleY);
    path.lineTo(45 * scaleX, 8 * scaleY);
    path.lineTo(65 * scaleX, 7 * scaleY);
    path.lineTo(80 * scaleX, 18 * scaleY);
    path.lineTo(95 * scaleX, 24 * scaleY);
    path.lineTo(120 * scaleX, 25 * scaleY);

    canvas.drawPath(path, pathPaint);

    // Draw Terminus endpoint dot: circle at (120, 25) radius 2.5
    final circlePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(120 * scaleX, 25 * scaleY), 2.5 * scaleY, circlePaint);
  }

  @override
  bool shouldRepaint(covariant _PressureSparklinePainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.thresholdColor != thresholdColor;
  }
}
