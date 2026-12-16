import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/acceleration_reading.dart';

class DeviceAccelerometerDataSource {
  Stream<AccelerationReading> watchReadings() {
    return accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 100),
    ).map(
      (event) => AccelerationReading(
        x: event.x,
        y: event.y,
        z: event.z,
        isSimulated: false,
      ),
    );
  }
}
