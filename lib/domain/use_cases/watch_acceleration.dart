import '../entities/acceleration_reading.dart';
import '../repositories/accelerometer_repository.dart';

class WatchAcceleration {
  const WatchAcceleration(this._repository);

  final AccelerometerRepository _repository;

  Stream<AccelerationReading> call({required bool simulated}) {
    return simulated
        ? _repository.watchSimulatedReadings()
        : _repository.watchRealReadings();
  }
}
