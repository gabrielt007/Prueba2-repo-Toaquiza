import '../entities/fall_event.dart';
import '../repositories/fall_event_repository.dart';

class WatchFallAlerts {
  const WatchFallAlerts(this._repository);

  final FallEventRepository _repository;

  Stream<List<FallEvent>> call() {
    return _repository.watchConfirmedFalls();
  }
}
