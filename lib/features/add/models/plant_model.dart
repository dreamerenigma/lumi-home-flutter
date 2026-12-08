class PlantModel {
  final String id;
  final String scientificName;
  final String? commonName;
  final String? rank;
  final String? kingdom;

  const PlantModel({
    required this.id,
    required this.scientificName,
    this.commonName,
    this.rank,
    this.kingdom,
  });
}
