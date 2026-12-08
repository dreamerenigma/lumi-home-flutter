import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  final http.Client _client;
  final bool _ownsClient;

  WeatherService({
    http.Client? client
  }): _client = client ?? http.Client(), _ownsClient = client == null;

  Future<WeatherModel> getWeather({required double latitude, required double longitude}) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'daily': 'temperature_2m_max,temperature_2m_min,weather_code',
        'forecast_days': '1',
        'timezone': 'auto',
      },
    );

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Ошибка получения погоды. Код: ${response.statusCode}');
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final daily = data['daily'] as Map<String, dynamic>?;

      if (daily == null) {
        throw Exception('Данные о погоде отсутствуют');
      }

      final temperatureMax = daily['temperature_2m_max'];
      final temperatureMin = daily['temperature_2m_min'];
      final weatherCode = daily['weather_code'];

      if (temperatureMax is! List || temperatureMin is! List || weatherCode is! List || temperatureMax.isEmpty || temperatureMin.isEmpty || weatherCode.isEmpty) {
        throw Exception('Некорректные данные прогноза погоды');
      }

      return WeatherModel(
        temperatureMax: (temperatureMax.first as num).toDouble(),
        temperatureMin: (temperatureMin.first as num).toDouble(),
        weatherCode: (weatherCode.first as num).toInt(),
      );
    } catch (e) {
      throw Exception('Не удалось загрузить погоду: $e');
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
