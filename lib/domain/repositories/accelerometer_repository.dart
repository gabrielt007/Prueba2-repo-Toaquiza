import '../entities/acceleration_reading.dart';

abstract interface class AccelerometerRepository {
  Stream<AccelerationReading> watchRealReadings();
  Stream<AccelerationReading> watchSimulatedReadings();
  Future<void> setSimulatedAcceleration(double magnitude);
  Future<void> simulateFall();
}
