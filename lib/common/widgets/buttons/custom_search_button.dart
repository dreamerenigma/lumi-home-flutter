import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:ionicons/ionicons.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_sizes.dart';
import '../../../utils/popups/custom_tooltip.dart';

class CustomSearchButton extends StatelessWidget {
  final AnimationController searchController;
  final Animation<double> searchScaleAnimation;
  final VoidCallback? onPressed;
  final EdgeInsets? padding;

  const CustomSearchButton({
    super.key,
    required this.searchController,
    required this.searchScaleAnimation,
    this.onPressed,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTooltip(
      message: 'Поиск в чате (Ctrl+Shift+F)',
      verticalOffset: -70,
      horizontalOffset: -35,
      child: Padding(
        padding: padding ?? const EdgeInsets.only(right: 10, top: 10),
        child: InkWell(
          onTapDown: (_) => searchController.forward(),
          onTapUp: (_) => searchController.reverse(),
          onTapCancel: () => searchController.reverse(),
          onTap: () async {
            await searchController.forward();
            await searchController.reverse();
            onPressed?.call();
          },
          mouseCursor: SystemMouseCursors.basic,
          borderRadius: BorderRadius.circular(6),
          splashColor: AppColors.transparent,
          highlightColor: context.isDarkMode ? AppColors.steelGrey.withAlpha((0.3 * 255).toInt()) : AppColors.grey,
          hoverColor: context.isDarkMode ? AppColors.lightSoftNight.withAlpha((0.3 * 255).toInt()) : AppColors.steelGrey,
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.rotationY(math.pi),
              child: ScaleTransition(
                scale: searchScaleAnimation,
                child: Icon(Ionicons.searchOutline, size: AppSizes.iconLg, color: context.isDarkMode ? AppColors.grey : AppColors.darkBackground),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
