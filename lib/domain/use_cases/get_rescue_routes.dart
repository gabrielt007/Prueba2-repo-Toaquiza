import '../entities/rescue_route.dart';
import '../repositories/rescue_route_repository.dart';

class GetRescueRoutes {
  const GetRescueRoutes(this._repository);

  final RescueRouteRepository _repository;

  Future<List<RescueRoute>> call() => _repository.getRoutes();
}
