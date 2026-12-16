import 'dart:async';

import '../../domain/entities/acceleration_reading.dart';
import '../../domain/repositories/accelerometer_repository.dart';
import '../data_sources/device_accelerometer_data_source.dart';

class AccelerometerRepositoryImpl implements AccelerometerRepository {
  AccelerometerRepositoryImpl(this._deviceDataSource);

  final DeviceAccelerometerDataSource _deviceDataSource;
  final StreamController<AccelerationReading> _simulatedReadings =
      StreamController<AccelerationReading>.broadcast(sync: true);
  AccelerationReading _currentSimulatedReading = const AccelerationReading(
    x: 0,
    y: 0,
    z: 9.8,
    isSimulated: true,
  );

  @override
  Stream<AccelerationReading> watchRealReadings() {
    return _deviceDataSource.watchReadings();
  }

  @override
  Stream<AccelerationReading> watchSimulatedReadings() async* {
    yield _currentSimulatedReading;
    yield* _simulatedReadings.stream;
  }

  @override
  Future<void> setSimulatedAcceleration(double magnitude) async {
    if (!magnitude.isFinite || magnitude < 0 || magnitude > 30) {
      throw ArgumentError.value(magnitude, 'magnitude');
    }
    _emitSimulatedReading(magnitude);
  }

  @override
  Future<void> simulateFall() async {
    _emitSimulatedReading(0.5);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _emitSimulatedReading(25);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _emitSimulatedReading(9.8);
  }

  void _emitSimulatedReading(double magnitude) {
    _currentSimulatedReading = AccelerationReading(
      x: 0,
      y: 0,
      z: magnitude,
      isSimulated: true,
    );
    _simulatedReadings.add(_currentSimulatedReading);
  }
}
