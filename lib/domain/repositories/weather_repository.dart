import '../entities/geo_position.dart';
import '../entities/weather_conditions.dart';

abstract interface class WeatherRepository {
  Future<WeatherConditions> getWeatherAt(GeoPosition position);
}
