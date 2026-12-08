import 'dart:convert';
import 'package:lumi_home/utils/constants/app_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city_model.dart';

class CityStorageService {
  Future<void> saveCity(CityModel city) async {
    final prefs = await SharedPreferences.getInstance();

    final cityData = {'name': city.name,
      'country': city.country,
      'country_code': city.countryCode,
      'latitude': city.latitude,
      'longitude': city.longitude,
      'admin1': city.admin1,
    };

    await prefs.setString(AppKeys.cityKey, jsonEncode(cityData));
  }

  Future<CityModel?> getSavedCity() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(AppKeys.cityKey);

    if (savedData == null) return null;

    try {
      final json = jsonDecode(savedData) as Map<String, dynamic>;
      return CityModel.fromJson(json);
    } catch (e) {
      await clearCity();
      return null;
    }
  }

  Future<void> clearCity() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.cityKey);
  }
}
