import '../entities/location_access_status.dart';
import '../repositories/position_tracking_repository.dart';

class StartPositionSending {
  static const Duration sendInterval = Duration(seconds: 15);

  const StartPositionSending(this._repository);

  final PositionTrackingRepository _repository;

  Future<LocationAccessStatus> call() {
    return _repository.startSendingPositions(interval: sendInterval);
  }
}
