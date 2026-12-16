import '../entities/fall_event.dart';

abstract interface class FallEventRepository {
  Future<void> saveConfirmedFall(FallEvent event);
  Stream<List<FallEvent>> watchConfirmedFalls();
}
