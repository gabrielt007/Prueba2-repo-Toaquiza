import '../entities/geo_position.dart';

abstract interface class LocationRepository {
  Future<GeoPosition?> getCurrentPosition();
}
