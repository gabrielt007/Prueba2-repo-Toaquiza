import '../../domain/entities/weather_conditions.dart';

class WeatherConditionsModel {
  const WeatherConditionsModel({
    required this.temperatureCelsius,
    required this.windSpeedKmh,
  });

  factory WeatherConditionsModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Respuesta sin datos actuales del clima.');
    }

    final temperature = current['temperature_2m'];
    final windSpeed = current['wind_speed_10m'];
    if (temperature is! num ||
        windSpeed is! num ||
        !temperature.toDouble().isFinite ||
        !windSpeed.toDouble().isFinite) {
      throw const FormatException('Respuesta de clima con valores inválidos.');
    }

    return WeatherConditionsModel(
      temperatureCelsius: temperature.toDouble(),
      windSpeedKmh: windSpeed.toDouble(),
    );
  }

  final double temperatureCelsius;
  final double windSpeedKmh;

  WeatherConditions toEntity() {
    return WeatherConditions(
      temperatureCelsius: temperatureCelsius,
      windSpeedKmh: windSpeedKmh,
    );
  }
}
