class PhotographyTipModel {
  final String text;
  final String beforeImage;
  final String afterImage;
  final double arrowStartFactor;
  final double arrowEndFactor;


  const PhotographyTipModel({
    required this.text,
    required this.beforeImage,
    required this.afterImage,
    this.arrowStartFactor = 0.25,
    this.arrowEndFactor = 0.75,
  });
}
