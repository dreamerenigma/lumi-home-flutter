import 'package:lumi_home/features/plants/widgets/popups/items/app_popup_menu_item.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppPopupMenuButton<T> extends StatelessWidget {
  final List<AppPopupMenuItem> items;
  final Color? menuColor;
  final Color? iconColor;
  final double iconSize;
  final double elevation;
  final double? menuWidth;
  final EdgeInsetsGeometry padding;
  final IconData icon;
  final Offset offset;
  final ShapeBorder? shape;
  final PopupMenuPosition position;

  const AppPopupMenuButton({
    super.key,
    required this.items,
    this.menuColor,
    this.iconColor,
    this.iconSize = 22,
    this.elevation = 8,
    this.menuWidth,
    this.padding = EdgeInsets.zero,
    this.icon = Icons.more_vert_rounded,
    this.offset = Offset.zero,
    this.shape,
    this.position = PopupMenuPosition.over,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      icon: Icon(icon, color: iconColor ?? AppColors.darkGrey, size: iconSize),
      color: menuColor ?? AppColors.youngNight,
      elevation: elevation,
      padding: padding,
      offset: offset,
      constraints: BoxConstraints(minWidth: menuWidth ?? 0, maxWidth: menuWidth ?? double.infinity),
      shape: shape ?? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) {
        return List.generate(items.length, (index) {
          return PopupMenuItem<int>(value: index, padding: EdgeInsets.zero, child: items[index]);
        });
      },
      onSelected: (index) {
        items[index].onTap?.call();
      },
    );
  }
}
