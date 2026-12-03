class PlantBotanicalInfoModel {
  final String genus;
  final String family;
  final String order;
  final String plantClass;
  final String type;
  final String alsoKnownAs;

  const PlantBotanicalInfoModel({
    required this.genus,
    required this.family,
    required this.order,
    required this.plantClass,
    required this.type,
    required this.alsoKnownAs,
  });

  factory PlantBotanicalInfoModel.fromJson(Map<String, dynamic> json) {
    return PlantBotanicalInfoModel(
      genus: json['genus'] ?? '',
      family: json['family'] ?? '',
      order: json['order'] ?? '',
      plantClass: json['plantClass'] ?? '',
      type: json['type'] ?? '',
      alsoKnownAs: json['alsoKnownAs'] ?? '',
    );
  }
}
