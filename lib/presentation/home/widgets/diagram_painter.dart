import 'package:flutter/material.dart';

class DiagramLinesPainter extends CustomPainter {
  final Offset centerOffset;
  final List<Offset> satelliteOffsets;
  final Color lineColor;
  final double progress;
  final double pulseValue;

  DiagramLinesPainter({
    required this.centerOffset,
    required this.satelliteOffsets,
    required this.lineColor,
    required this.progress,
    required this.pulseValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final linePaint = Paint()
      // INCREASED VISIBILITY HERE:
      ..color = lineColor
          .withOpacity(0.8) // Was 0.3, now 0.8 (Much clearer)
      ..strokeWidth =
          3.0 // Was 2.0, now 3.0 (Thicker)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Pulse Effect (unchanged logic, just brighter)
    final Gradient pulseGradient = RadialGradient(
      center: Alignment.center,
      radius: 0.8,
      colors: [
        lineColor.withOpacity(0.8), // Match base opacity
        lineColor.withOpacity(0.2),
        lineColor.withOpacity(0.8),
      ],
      stops: [0.0, (pulseValue - 0.2).clamp(0.0, 1.0), 1.0],
      tileMode: TileMode.clamp,
    );

    if (progress > 0.9) {
      linePaint.shader = pulseGradient.createShader(
        Rect.fromCircle(center: centerOffset, radius: 250),
      );
    }

    for (var endPoint in satelliteOffsets) {
      final path = Path();
      path.moveTo(centerOffset.dx, centerOffset.dy);

      final double midX = (centerOffset.dx + endPoint.dx) / 2;
      final controlPoint1 = Offset(midX, centerOffset.dy);
      final controlPoint2 = Offset(midX, endPoint.dy);

      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        endPoint.dx,
        endPoint.dy,
      );

      final pathMetrics = path.computeMetrics();
      for (var metric in pathMetrics) {
        final extractPath = metric.extractPath(0.0, metric.length * progress);
        canvas.drawPath(extractPath, linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DiagramLinesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulseValue != pulseValue;
}
