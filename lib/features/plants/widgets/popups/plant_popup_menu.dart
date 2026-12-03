import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class PlantPopupMenu extends StatelessWidget {
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onWater;
  final VoidCallback onDelete;
  final Offset offset;
  final IconData icon;

  const PlantPopupMenu({
    super.key,
    required this.onOpen,
    required this.onEdit,
    required this.onWater,
    required this.onDelete,
    this.offset = const Offset(-8, 0),
    this.icon = Icons.more_vert_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return TooltipTheme(
      data: TooltipThemeData(decoration: BoxDecoration(color: context.isDarkMode ? AppColors.black : AppColors.white, borderRadius: BorderRadius.circular(8))),
      child: Theme(
        data: Theme.of(context).copyWith(splashColor: AppColors.darkerGrey, highlightColor: AppColors.darkerGrey, hoverColor: AppColors.darkerGrey),
        child: PopupMenuButton<String>(
          tooltip: 'Больше',
          position: PopupMenuPosition.under,
          offset: offset,
          elevation: 4,
          menuPadding: const EdgeInsets.symmetric(vertical: 4),
          constraints: const BoxConstraints(minWidth: 0, maxWidth: 265),
          icon: Icon(icon, size: 25),
          color: context.isDarkMode ? AppColors.darkSlate : AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.pressed)) {
                return context.isDarkMode ? AppColors.softNight : AppColors.lightGrey;
              }

              return AppColors.transparent;
            }),
            shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            overlayColor: WidgetStateProperty.all(AppColors.softNight.withAlpha((0.1 * 255).toInt())),
          ),
          onSelected: (value) {
            switch (value) {
              case 'open':
                onOpen();
                break;
              case 'edit':
                onEdit();
                break;
              case 'water':
                onWater();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'open',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AppPopupMenuItem(
                icon: Icon(Icons.visibility_outlined, size: 22, color: AppColors.darkGrey),
                text: 'Исправить определение',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
            const PopupMenuDivider(height: 8, thickness: 1),
            PopupMenuItem(
              value: 'edit',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AppPopupMenuItem(
                icon: Icon(Icons.edit_outlined, size: 22, color: AppColors.darkGrey),
                text: 'Изменить имя',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
            const PopupMenuDivider(height: 8, thickness: 1),
            PopupMenuItem(
              value: 'water',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AppPopupMenuItem(
                icon: Icon(Icons.water_drop_outlined, size: 22, color: AppColors.darkGrey),
                text: 'Добавить заметки',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
            const PopupMenuDivider(height: 8, thickness: 1),
            PopupMenuItem(
              value: 'delete',
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AppPopupMenuItem(
                icon: Icon(Icons.delete_outline, size: 22, color: AppColors.darkGrey),
                text: 'Удалить',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
