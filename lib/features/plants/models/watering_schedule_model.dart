class WateringScheduleModel {
  final int intervalDays;
  final DateTime? lastWateredAt;
  final DateTime? nextWateringAt;

  const WateringScheduleModel({
    required this.intervalDays,
    this.lastWateredAt,
    this.nextWateringAt,
  });
}
