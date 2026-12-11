import 'package:material_ui/material_ui.dart';

class CareNotificationSettingsModel {
  final bool isEnabled;
  final TimeOfDay time;

  const CareNotificationSettingsModel({
    required this.isEnabled,
    required this.time,
  });

  Map<String, dynamic> toMap() {
    return {'isEnabled': isEnabled, 'hour': time.hour, 'minute': time.minute};
  }

  factory CareNotificationSettingsModel.fromMap(Map<String, dynamic> map,) {
    return CareNotificationSettingsModel(
      isEnabled: map['isEnabled'] as bool? ?? true,
      time: TimeOfDay(hour: (map['hour'] as num?)?.toInt() ?? 15, minute: (map['minute'] as num?)?.toInt() ?? 0),
    );
  }

  factory CareNotificationSettingsModel.initial() {
    return const CareNotificationSettingsModel(isEnabled: true, time: TimeOfDay(hour: 15, minute: 0));
  }

  String get formattedTime => '${time.hour.toString().padLeft(2, '0')}:''${time.minute.toString().padLeft(2, '0')}';
}
