import 'package:material_ui/material_ui.dart';

class SettingsOptionModel {
  final String iconPath;
  final String title;
  final String? subtitle;
  final String? trailingIconPath;
  final String? trailingText;
  final bool showArrow;
  final bool hasSwitch;
  final bool switchValue;
  final Function(bool)? onSwitchChanged;
  final VoidCallback? onTap;

  SettingsOptionModel({
    required this.iconPath,
    required this.title,
    this.subtitle,
    this.trailingIconPath,
    this.trailingText,
    this.showArrow = true,
    this.hasSwitch = false,
    this.switchValue = false,
    this.onSwitchChanged,
    this.onTap,
  });
}
