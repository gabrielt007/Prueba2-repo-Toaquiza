abstract interface class PositionTrackingRepository {
  Future<void> startSendingPositions();
  Future<void> stopSendingPositions();
}
