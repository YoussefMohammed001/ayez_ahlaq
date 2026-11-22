import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'snip_motion.dart';

class ScissorsPainter extends CustomPainter {
  final Animation<double> cycle;
  final Color color;
  final double closedAngle;
  final double openAngle;

  ScissorsPainter({
    required this.cycle,
    required this.color,
    required this.closedAngle,
    required this.openAngle,
  }) : super(repaint: cycle);

  double get angle =>
      closedAngle + (openAngle - closedAngle) * SnipMotion.opening(cycle.value);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width * 0.8;
    final bladeLength = unit * 0.46;
    final handleDistance = unit * 0.26;
    final ringRadius = unit * 0.1;
    final stroke = unit * 0.065;

    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(math.pi / 2);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    for (final side in const [1.0, -1.0]) {
      final direction = Offset(math.sin(angle) * side, -math.cos(angle));
      final tip = direction * bladeLength;
      final handle = direction * -handleDistance;

      canvas.drawLine(handle, tip, paint);
      canvas.drawCircle(handle - direction * ringRadius, ringRadius, paint);
    }

    canvas.drawCircle(
      Offset.zero,
      stroke * 0.7,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(ScissorsPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.closedAngle != closedAngle ||
      oldDelegate.openAngle != openAngle;
}
