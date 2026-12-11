import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../common/widgets/animations/scale_on_tap.dart';

class GridItemWidget extends StatelessWidget {
  final Widget icon;
  final String text;
  final VoidCallback? onTap;

  const GridItemWidget({super.key, required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      onTap: () => Navigator.pop(context),
      child: Container(
        decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.grey, borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              icon,
              const SizedBox(height: 8),
              Text(text, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: 13), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}