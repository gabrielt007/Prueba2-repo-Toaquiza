import '../repositories/position_tracking_repository.dart';

class StopPositionSending {
  const StopPositionSending(this._repository);

  final PositionTrackingRepository _repository;

  Future<void> call() => _repository.stopSendingPositions();
}
