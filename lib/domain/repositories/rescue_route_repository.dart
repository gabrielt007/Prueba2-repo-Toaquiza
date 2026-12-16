import '../entities/rescue_route.dart';

abstract interface class RescueRouteRepository {
  Future<List<RescueRoute>> getRoutes();
}
