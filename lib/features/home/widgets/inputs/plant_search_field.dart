import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';

class PlantSearchField extends StatelessWidget {
  final VoidCallback? onTap;
  final TextEditingController? controller;

  const PlantSearchField({
    super.key,
    this.onTap,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(30),
          splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
          highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
          onTap: onTap,
          child: IgnorePointer(
            child: TextSelectionTheme(
              data: TextSelectionThemeData(
                cursorColor: AppColors.primary,
                selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                selectionHandleColor: AppColors.primary,
              ),
              child: TextField(
                controller: controller,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: 'Поиск растений',
                  hintStyle: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                  prefixIcon: Icon(Icons.search, size: 23, color: AppColors.buttonDisabled),
                  filled: true,
                  fillColor: AppColors.circleGreenDark,
                  contentPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 2),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: AppColors.greenDark, width: 1.5)),
                ),
                style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
