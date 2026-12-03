import 'package:lumi_home/core/enum/plant_timeline_event_type.dart';

class PlantTimelineEventModel {
  final DateTime date;
  final PlantTimelineEventType type;
  final String title;

  const PlantTimelineEventModel({
    required this.date,
    required this.type,
    required this.title,
  });
}
