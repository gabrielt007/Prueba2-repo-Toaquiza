import '../../domain/entities/geo_position.dart';
import '../../domain/repositories/location_repository.dart';
import '../data_sources/location_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(this._dataSource);

  final LocationDataSource _dataSource;

  @override
  Future<GeoPosition?> getCurrentPosition() {
    return _dataSource.getCurrentPosition();
  }
}
