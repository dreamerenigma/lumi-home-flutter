import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../common/widgets/animations/scale_on_tap.dart';
import '../buttons/close_button_circle.dart';

void showToolsBottomDialog(BuildContext context, {bool showIncorrectIdentification = false}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    useRootNavigator: true,
    backgroundColor: context.isDarkMode ? AppColors.youngNight : AppColors.white,
    barrierColor: AppColors.black.withAlpha((0.5 * 255).toInt()),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) {
      return SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text("Есть мнения или \nкомментарии?", style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  SizedBox(height: 16),
                  _buildOption(context, icon: Icon(Icons.favorite_border_rounded, size: 26), text: "Мне это нравится"),
                  if (showIncorrectIdentification)
                    _buildOption(
                      context,
                      icon: SvgPicture.asset(AppVectors.scanClose, width: 26, height: 26, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                      text: "Неправильная идентификация",
                      showArrow: true,
                    ),
                  _buildOption(
                    context,
                    icon: SvgPicture.asset(AppVectors.error, width: 26, height: 26, colorFilter: ColorFilter.mode(context.isDarkMode ? AppColors.white : AppColors.black, BlendMode.srcIn)),
                    text: "Ошибка в содержании",
                    showArrow: true,
                  ),
                  _buildOption(
                    context,
                    icon: Icon(TablerIcons.message, size: 26),
                    text: "Больше рекомендаций",
                    showArrow: true,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 15,
              right: 16,
              child: CloseButtonCircle(
                onTap: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildOption(BuildContext context, {required Widget icon, required String text, bool showArrow = false}) {
  return ScaleOnTap(
    onTap: () => Navigator.pop(context),
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(color: context.isDarkMode ? AppColors.softNight : AppColors.lightGrey, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Text(text, style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
          const Spacer(),
          if (showArrow) ...[
            Icon(Icons.arrow_forward_ios_rounded, size: 18, color: AppColors.borderSecondary),
          ],
        ],
      ),
    ),
  );
}
