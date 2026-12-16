import '../../domain/repositories/position_tracking_repository.dart';

class PositionTrackingRepositoryImpl implements PositionTrackingRepository {
  bool _isSendingPositions = false;

  bool get isSendingPositions => _isSendingPositions;

  @override
  Future<void> startSendingPositions() async {
    _isSendingPositions = true;
  }

  @override
  Future<void> stopSendingPositions() async {
    _isSendingPositions = false;
  }
}
