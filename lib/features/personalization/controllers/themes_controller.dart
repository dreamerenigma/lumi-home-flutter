import 'package:lumi_home/features/personalization/widgets/dialogs/light_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../generated/l10n/l10n.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../widgets/tiles/custom_radio_list_tile.dart';

class ThemesController extends GetxController {
  static ThemesController get instance => Get.find();
  final RxString selectedTheme = 'system'.obs;
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final GetStorage box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    selectedTheme.value = box.read('selectedTheme') ?? 'system';
    applyTheme(selectedTheme.value);
  }

  ThemeMode getThemeMode() {
    switch (selectedTheme.value) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  void setTheme(String theme) {
    selectedTheme.value = theme;

    box.write('selectedTheme', theme);

    applyTheme(theme);
  }

  void applyTheme(String theme) {
    switch (theme) {
      case 'light':
        themeMode.value = ThemeMode.light;
        break;
      case 'dark':
        themeMode.value = ThemeMode.dark;
        break;
      default:
        themeMode.value = ThemeMode.system;
    }
  }

  String getThemeDescription() {
    switch (selectedTheme.value) {
      case 'dark':
        return 'Темная';
      case 'system':
        return 'Системная';
      default:
        return 'Светлая';
    }
  }

  Future<void> showThemeSelectionDialog(BuildContext context) async {
    String tempTheme = selectedTheme.value;

    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final iconColor = context.isDarkMode ? AppColors.white : AppColors.black;
            final accentColor = colorsController.getColor(colorsController.selectedColorScheme.value,);

            return AlertDialog(
              backgroundColor: context.isDarkMode ? AppColors.blackGrey : AppColors.white,
              title: Text(S.of(context).selectTheme),
              contentPadding: EdgeInsets.zero,
              titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              actionsPadding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomRadioListTile(
                    icon: Icons.settings,
                    title: Text(S.of(context).system),
                    value: 'system',
                    groupValue: tempTheme,
                    onChanged: (value) {
                      setDialogState(() {
                        tempTheme = value as String;
                      });
                    },
                    iconColor: iconColor,
                  ),
                  CustomRadioListTile(
                    icon: Icons.brightness_6,
                    title: Text(S.of(context).light),
                    value: 'light',
                    groupValue: tempTheme,
                    onChanged: (value) {
                      setDialogState(() {
                        tempTheme = value as String;
                      });
                    },
                    iconColor: iconColor,
                  ),
                  CustomRadioListTile(
                    icon: Icons.brightness_2,
                    title: Text(S.of(context).dark),
                    value: 'dark',
                    groupValue: tempTheme,
                    onChanged: (value) {
                      setDialogState(() {
                        tempTheme = value as String;
                      });
                    },
                    iconColor: iconColor,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: accentColor,
                    backgroundColor: accentColor.withAlpha(26),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(S.of(context).cancel, style: TextStyle(color: accentColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ),
                TextButton(
                  onPressed: () {
                    setTheme(tempTheme);
                    Navigator.pop(dialogContext);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: accentColor,
                    backgroundColor: accentColor.withAlpha(26),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: Text(S.of(context).ok, style: TextStyle(color: accentColor, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w400)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
