import '../entities/acceleration_reading.dart';

class DetectFall {
  static const double freeFallThreshold = 2.0;
  static const double impactThreshold = 20.0;
  static const Duration maximumImpactDelay = Duration(seconds: 2);

  DateTime? _freeFallStartedAt;

  bool call(AccelerationReading reading, {DateTime? timestamp}) {
    final now = timestamp ?? DateTime.now();
    final magnitude = reading.magnitude;

    if (magnitude < freeFallThreshold) {
      _freeFallStartedAt ??= now;
      return false;
    }

    final freeFallStartedAt = _freeFallStartedAt;
    if (freeFallStartedAt == null) return false;
    _freeFallStartedAt = null;

    final freeFallDuration = now.difference(freeFallStartedAt);
    return magnitude >= impactThreshold &&
        freeFallDuration <= maximumImpactDelay;
  }

  void reset() {
    _freeFallStartedAt = null;
  }
}
