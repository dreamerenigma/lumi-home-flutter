class UserLocationModel {
  final String? city;
  final String? country;
  final String? countryCode;
  final double? latitude;
  final double? longitude;
  final bool isFromGps;

  const UserLocationModel({
    this.city,
    this.country,
    this.countryCode,
    this.latitude,
    this.longitude,
    required this.isFromGps,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
}
