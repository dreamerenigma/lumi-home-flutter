import 'dart:ui';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/user_location_model.dart';

class LocationService {
  final Geocoding _geocoding = Geocoding();

  Future<UserLocationModel> getUserLocation() async {
    try {
      final isLocationEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!isLocationEnabled) {
        return _getDeviceRegion();
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return _getDeviceRegion();
      }

      final position = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 12)));

      return await _getLocationFromCoordinates(position);
    } catch (e) {
      return _getDeviceRegion();
    }
  }

  Future<UserLocationModel> _getLocationFromCoordinates(Position position) async {
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final city = _firstNotEmpty([placemark.locality, placemark.subAdministrativeArea, placemark.administrativeArea]);

        return UserLocationModel(
          city: city,
          country: placemark.country,
          countryCode: placemark.isoCountryCode,
          latitude: position.latitude,
          longitude: position.longitude,
          isFromGps: true,
        );
      }
    } catch (e) {
      // Не теряем координаты, даже если адрес определить не удалось.
    }

    return UserLocationModel(latitude: position.latitude, longitude: position.longitude, isFromGps: true);
  }

  UserLocationModel _getDeviceRegion() {
    final locale = PlatformDispatcher.instance.locale;

    return UserLocationModel(countryCode: locale.countryCode, isFromGps: false);
  }

  String? _firstNotEmpty(List<String?> values) {
    for (final value in values) {
      final result = value?.trim();

      if (result != null && result.isNotEmpty) {
        return result;
      }
    }

    return null;
  }
}
