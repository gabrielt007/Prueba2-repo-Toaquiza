import 'dart:math' as math;

class AccelerationReading {
  const AccelerationReading({
    required this.x,
    required this.y,
    required this.z,
    required this.isSimulated,
  });

  final double x;
  final double y;
  final double z;
  final bool isSimulated;

  double get magnitude => math.sqrt(x * x + y * y + z * z);
}
