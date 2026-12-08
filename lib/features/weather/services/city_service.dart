import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/city_model.dart';

class CityService {
  final http.Client _client;
  final bool _ownsClient;

  CityService({
    http.Client? client
  }): _client = client ?? http.Client(), _ownsClient = client == null;

  Future<List<CityModel>> searchCities(String query, {String? countryCode, int count = 10}) async {
    final normalizedQuery = query.trim();

    if (normalizedQuery.length < 2) {
      return [];
    }

    final parameters = <String, String>{'name': normalizedQuery, 'count': count.toString(), 'language': 'ru', 'format': 'json'};

    if (countryCode != null && countryCode.isNotEmpty) {
      parameters['countryCode'] = countryCode.toUpperCase();
    }

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', parameters);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Ошибка поиска городов: ${response.statusCode}');
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

      final results = data['results'] as List?;

      if (results == null || results.isEmpty) {
        return [];
      }

      return results.whereType<Map<String, dynamic>>().map(CityModel.fromJson).toList();
    } catch (e) {
      throw Exception('Не удалось выполнить поиск города: $e');
    }
  }

  Future<CityModel?> getCityByName(String cityName, {String? countryCode}) async {
    final cities = await searchCities(cityName, countryCode: countryCode, count: 10);

    if (cities.isEmpty) return null;

    final normalizedName = cityName.trim().toLowerCase();

    for (final city in cities) {
      if (city.name.toLowerCase() == normalizedName) {
        return city;
      }
    }

    return cities.first;
  }

  List<String> getPopularCities(String? countryCode) {
    switch (countryCode?.toUpperCase()) {
      case 'RU':
        return ['Москва', 'Санкт-Петербург', 'Новосибирск', 'Екатеринбург', 'Нижний Новгород', 'Казань', 'Челябинск', 'Омск', 'Самара', 'Ростов-на-Дону'];
      case 'LV':
        return ['Рига', 'Даугавпилс', 'Лиепая', 'Елгава', 'Юрмала', 'Вентспилс', 'Резекне', 'Валмиера', 'Екабпилс', 'Огре'];
      case 'LT':
        return ['Вильнюс', 'Каунас', 'Клайпеда', 'Шяуляй', 'Паневежис', 'Алитус', 'Мариямполе', 'Мажейкяй', 'Йонава', 'Утена'];
      case 'EE':
        return ['Таллин', 'Тарту', 'Нарва', 'Пярну', 'Кохтла-Ярве', 'Вильянди', 'Раквере', 'Маарду', 'Силламяэ', 'Курессааре'];
      default:
        return ['Москва', 'Лондон', 'Берлин', 'Париж', 'Рим', 'Мадрид', 'Варшава', 'Прага', 'Стокгольм', 'Амстердам'];
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
