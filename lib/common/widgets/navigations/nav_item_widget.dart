import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:lumi_home/common/widgets/navigations/nav_item_data.dart';
import 'package:lumi_home/providers/navigation_controller.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class NavItemWidget extends StatefulWidget {
  final NavItemData item;
  final int index;
  final int itemCount;

  const NavItemWidget({super.key, required this.item, required this.index, required this.itemCount});

  @override
  State<NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends State<NavItemWidget> {
  double tapScale = 1.0;

  void _onTapDown() {
    setState(() {
      tapScale = 1.05;
    });
  }

  void _onTapUpOrCancel() {
    setState(() {
      tapScale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NavigationController>();

    EdgeInsets padding;
    if (widget.index == 0) {
      padding = const EdgeInsets.only(left: 5, right: 0);
    } else if (widget.index == widget.itemCount - 1) {
      padding = const EdgeInsets.only(left: 0, right: 5);
    } else {
      padding = const EdgeInsets.symmetric(horizontal: 0);
    }

    return Obx(() {
      final isSelected = controller.selectedIndex.value == widget.index;
      final activeColor = AppColors.primary;
      final inactiveColor = AppColors.grey;

      return GestureDetector(
        onTap: () => controller.selectedIndex.value = widget.index,
        onTapDown: (_) => _onTapDown(),
        onTapUp: (_) => _onTapUpOrCancel(),
        onTapCancel: () => _onTapUpOrCancel(),
        child: Padding(
          padding: padding,
          child: AnimatedScale(
            scale: tapScale,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: isSelected ? AppColors.primaryDark.withAlpha((0.2 * 255).toInt()) : AppColors.transparent, borderRadius: BorderRadius.circular(35)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: IconTheme(data: IconThemeData(color: isSelected ? activeColor : inactiveColor), child: isSelected ? widget.item.activeIcon : widget.item.icon),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(widget.item.label, style: TextStyle(color: isSelected ? activeColor : inactiveColor, fontSize: 11, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
