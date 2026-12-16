import 'package:cotopaxi_rescue/data/repositories/weather_repository_impl.dart';
import 'package:cotopaxi_rescue/domain/entities/geo_position.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const position = GeoPosition(latitude: -0.7, longitude: -78.5);

  test(
    'consulta Open-Meteo con las coordenadas y parsea clima actual',
    () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        expect(request.url.path, '/v1/forecast');
        expect(request.url.queryParameters['latitude'], '-0.7');
        expect(request.url.queryParameters['longitude'], '-78.5');
        expect(
          request.url.queryParameters['current'],
          'temperature_2m,wind_speed_10m',
        );
        expect(request.url.queryParameters['wind_speed_unit'], 'kmh');
        return http.Response(
          '{"current":{"temperature_2m":4.2,"wind_speed_10m":12.5}}',
          200,
        );
      });

      final result = await WeatherRepositoryImpl(client).getWeatherAt(position);

      expect(result.temperatureCelsius, 4.2);
      expect(result.windSpeedKmh, 12.5);
      client.close();
    },
  );

  test('falla explícitamente ante una respuesta inválida', () async {
    final client = MockClient(
      (_) async => http.Response('{"current":{"temperature_2m":"frío"}}', 200),
    );

    await expectLater(
      WeatherRepositoryImpl(client).getWeatherAt(position),
      throwsFormatException,
    );
    client.close();
  });

  test('falla explícitamente cuando Open-Meteo devuelve error HTTP', () async {
    final client = MockClient((_) async => http.Response('unavailable', 503));

    await expectLater(
      WeatherRepositoryImpl(client).getWeatherAt(position),
      throwsA(isA<WeatherApiException>()),
    );
    client.close();
  });
}
