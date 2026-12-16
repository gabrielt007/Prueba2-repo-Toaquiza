import '../repositories/position_tracking_repository.dart';

class StartPositionSending {
  const StartPositionSending(this._repository);

  final PositionTrackingRepository _repository;

  Future<void> call() => _repository.startSendingPositions();
}
