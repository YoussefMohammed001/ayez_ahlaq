import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'scissors_painter.dart';

class ScissorsLoader extends StatefulWidget {
  final Color color;
  final double size;

  const ScissorsLoader({super.key, required this.color, this.size = 44});

  @override
  State<ScissorsLoader> createState() => _ScissorsLoaderState();
}

class _ScissorsLoaderState extends State<ScissorsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  )..repeat();

  @override
  void dispose() {
    _snip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.size.r;
    final width = side * 1.25;
    final height = side * 0.8;

    return RepaintBoundary(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: ScissorsPainter(
            cycle: _snip,
            color: widget.color,
            closedAngle: math.pi / 16,
            openAngle: math.pi / 6,
          ),
        ),
      ),
    );
  }
}
