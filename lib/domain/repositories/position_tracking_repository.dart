import '../entities/geo_position.dart';
import '../entities/location_access_status.dart';
import '../entities/position_sending_error.dart';

abstract interface class PositionTrackingRepository {
  Future<LocationAccessStatus> startSendingPositions({
    required Duration interval,
  });
  Future<void> stopSendingPositions();
  Stream<GeoPosition> watchAndinistaPosition();
  Stream<PositionSendingError> watchSendingErrors();
}
