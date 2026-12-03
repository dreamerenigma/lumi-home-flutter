class UserPlantModel {
  final String id;
  final String plantId;
  final DateTime addedAt;
  final DateTime? lastWateredAt;
  final DateTime? nextWateringAt;
  final String status;
  final double progress;

  const UserPlantModel({
    required this.id,
    required this.plantId,
    required this.addedAt,
    this.lastWateredAt,
    this.nextWateringAt,
    required this.status,
    required this.progress,
  });
}
