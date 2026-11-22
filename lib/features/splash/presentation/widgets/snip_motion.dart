import 'dart:math' as math;

class SnipMotion {
  const SnipMotion._();

  static double opening(double cycle) =>
      0.5 - 0.5 * math.cos(2 * math.pi * cycle);
}
