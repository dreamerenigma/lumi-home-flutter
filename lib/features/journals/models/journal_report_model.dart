class JournalReportModel {
  final String id;
  final DateTime date;
  final String title;
  final String description;
  final List<String> images;
  final double? temperature;
  final int? humidity;

  const JournalReportModel({
    required this.id,
    required this.date,
    required this.title,
    required this.description,
    this.images = const [],
    this.temperature,
    this.humidity,
  });
}
