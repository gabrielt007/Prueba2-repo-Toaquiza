import '../repositories/accelerometer_repository.dart';

class SimulateFall {
  const SimulateFall(this._repository);

  final AccelerometerRepository _repository;

  Future<void> call() => _repository.simulateFall();
}
