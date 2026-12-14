import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../utils/constants/app_sizes.dart';

class ActionTile extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback? onTap;
  final bool isSelected;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.isSelected = false,
  });

  bool get isAddButton => title.startsWith('+');

  @override
  Widget build(BuildContext context) {
    final baseColor = context.isDarkMode ? AppColors.greenCardDark : AppColors.lightGrey;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: isAddButton ? baseColor : (isSelected ? AppColors.primary.withAlpha((0.2 * 255).toInt()) : baseColor),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: SvgPicture.asset(icon, width: 40, height: 40)),
                  const SizedBox(width: 24),
                  Expanded(child: Text(title, style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.bold))),
                  if (!isAddButton)
                    Icon(isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked, size: 25, color: isSelected ? AppColors.primary : (context.isDarkMode ? AppColors.dividerGreenDark : AppColors.softGrey)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
