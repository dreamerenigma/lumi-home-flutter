class DiagnosisHistoryItemModel {
  final DateTime date;
  final String imagePath;
  final String diagnosis;
  final double markerLeft;
  final double markerTop;

  const DiagnosisHistoryItemModel({
    required this.date,
    required this.imagePath,
    required this.diagnosis,
    this.markerLeft = 0.4,
    this.markerTop = 0.3,
  });
}
