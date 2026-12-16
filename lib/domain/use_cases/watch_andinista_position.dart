import '../entities/geo_position.dart';
import '../repositories/position_tracking_repository.dart';

class WatchAndinistaPosition {
  const WatchAndinistaPosition(this._repository);

  final PositionTrackingRepository _repository;

  Stream<GeoPosition> call() => _repository.watchAndinistaPosition();
}
