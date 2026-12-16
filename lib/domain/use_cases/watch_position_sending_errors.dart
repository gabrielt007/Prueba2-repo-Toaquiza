import '../entities/position_sending_error.dart';
import '../repositories/position_tracking_repository.dart';

class WatchPositionSendingErrors {
  const WatchPositionSendingErrors(this._repository);

  final PositionTrackingRepository _repository;

  Stream<PositionSendingError> call() => _repository.watchSendingErrors();
}
