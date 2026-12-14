import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class AvatarPopupMenuButton extends StatelessWidget {
  final Widget child;
  final List<AppPopupMenuItem> items;
  final Color? menuColor;
  final double menuWidth;
  final Offset offset;

  const AvatarPopupMenuButton({
    super.key,
    required this.child,
    required this.items,
    this.menuColor,
    this.menuWidth = 230,
    this.offset = const Offset(0, 8),
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        splashFactory: NoSplash.splashFactory,
        highlightColor: AppColors.transparent,
        splashColor: AppColors.transparent,
        hoverColor: AppColors.transparent,
      ),
      child: PopupMenuTheme(
        data: const PopupMenuThemeData(
          menuPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
        child: PopupMenuButton<int>(
          tooltip: '',
          padding: EdgeInsets.zero,
          splashRadius: 0,
          offset: offset,
          useRootNavigator: false,
          position: PopupMenuPosition.under,
          color: menuColor ?? AppColors.deepNight,
          constraints: BoxConstraints(minWidth: menuWidth, maxWidth: menuWidth),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          itemBuilder: (context) {
            return List.generate(items.length, (index) {
              return PopupMenuItem<int>(
                value: index,
                height: 0,
                padding: EdgeInsets.zero,
                child: Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    splashFactory: NoSplash.splashFactory,
                    borderRadius: BorderRadius.circular(AppSizes.inputFieldRadius),
                    splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
                    highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
                    hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark.withAlpha((0.5 * 255).toInt()) : AppColors.grey,
                    onTap: () {
                      Navigator.pop(context);
                      items[index].onTap?.call();
                    },
                    child: items[index],
                  ),
                ),
              );
            });
          },
          onSelected: (index) {
            items[index].onTap?.call();
          },
          child: ClipOval(child: Material(color: AppColors.transparent, child: InkWell(customBorder: const CircleBorder(), splashFactory: NoSplash.splashFactory, onTap: null, child: child))),
        ),
      ),
    );
  }
}
