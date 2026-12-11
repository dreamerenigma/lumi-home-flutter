import 'package:material_ui/material_ui.dart';

class PlanFeatureItem {
  final String iconPath;
  final String title;
  final Color? iconColor;
  final double iconWidth;
  final double iconHeight;

  const PlanFeatureItem({
    required this.iconPath,
    required this.title,
    this.iconColor,
    this.iconWidth = 25,
    this.iconHeight = 25,
  });
}
