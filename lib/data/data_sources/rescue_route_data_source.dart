import '../models/rescue_route_model.dart';

abstract interface class RescueRouteDataSource {
  Future<List<RescueRouteModel>> fetchRoutes();
}
