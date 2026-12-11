import 'package:get_storage/get_storage.dart';
import 'package:lumi_home/features/personalization/models/care_notification_settings_model.dart';
import 'package:lumi_home/utils/constants/app_keys.dart';

class CareNotificationStorageService {
  final GetStorage _storage = GetStorage();

  CareNotificationSettingsModel getSettings() {
    final data = _storage.read(AppKeys.settingsKey);

    if (data == null) {
      return CareNotificationSettingsModel.initial();
    }

    return CareNotificationSettingsModel.fromMap(Map<String, dynamic>.from(data));
  }

  Future<void> saveSettings(CareNotificationSettingsModel settings) async {
    await _storage.write(AppKeys.settingsKey, settings.toMap());
  }
}
