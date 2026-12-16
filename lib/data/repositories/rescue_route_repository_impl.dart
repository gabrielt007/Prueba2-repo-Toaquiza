import '../../domain/entities/rescue_route.dart';
import '../../domain/repositories/rescue_route_repository.dart';
import '../data_sources/rescue_route_data_source.dart';

class RescueRouteRepositoryImpl implements RescueRouteRepository {
  const RescueRouteRepositoryImpl(this._dataSource);

  final RescueRouteDataSource _dataSource;

  @override
  Future<List<RescueRoute>> getRoutes() async {
    final models = await _dataSource.fetchRoutes();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }
}
