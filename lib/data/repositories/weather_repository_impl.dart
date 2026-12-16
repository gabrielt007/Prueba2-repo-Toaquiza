import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/geo_position.dart';
import '../../domain/entities/weather_conditions.dart';
import '../../domain/repositories/weather_repository.dart';
import '../models/weather_conditions_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._httpClient);

  static const Duration _requestTimeout = Duration(seconds: 10);

  final http.Client _httpClient;

  @override
  Future<WeatherConditions> getWeatherAt(GeoPosition position) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': position.latitude.toString(),
      'longitude': position.longitude.toString(),
      'current': 'temperature_2m,wind_speed_10m',
      'wind_speed_unit': 'kmh',
    });
    final response = await _httpClient.get(uri).timeout(_requestTimeout);
    if (response.statusCode != 200) {
      throw WeatherApiException(
        'Open-Meteo respondió HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respuesta de clima inválida.');
    }

    return WeatherConditionsModel.fromJson(decoded).toEntity();
  }
}

class WeatherApiException implements Exception {
  const WeatherApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
