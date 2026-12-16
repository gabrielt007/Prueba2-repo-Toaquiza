import '../repositories/accelerometer_repository.dart';

class SetSimulatedAcceleration {
  const SetSimulatedAcceleration(this._repository);

  final AccelerometerRepository _repository;

  Future<void> call(double magnitude) {
    return _repository.setSimulatedAcceleration(magnitude);
  }
}
