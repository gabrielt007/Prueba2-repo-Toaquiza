import '../entities/geo_position.dart';
import '../entities/weather_conditions.dart';
import '../repositories/weather_repository.dart';

class GetWeatherAtPosition {
  const GetWeatherAtPosition(this._repository);

  final WeatherRepository _repository;

  Future<WeatherConditions> call(GeoPosition position) {
    return _repository.getWeatherAt(position);
  }
}
