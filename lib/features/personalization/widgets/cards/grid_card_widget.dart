import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import '../../../../data/tools_data.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../../../common/widgets/animations/scale_on_tap.dart';

class GridCardWidget extends StatelessWidget {
  final GridCardItem item;
  final VoidCallback? onTap;

  const GridCardWidget({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      onTap: () => Navigator.pop(context),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(color: context.isDarkMode ? AppColors.greenCardDark : AppColors.grey, borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.topText, style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeBg, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(item.bottomText, style: TextStyle(color: context.isDarkMode ? AppColors.grey : AppColors.softGrey, fontWeight: FontWeight.w300)),
                  ],
                ),
              ),
              Positioned(bottom: -10, right: 0, child: SvgPicture.asset(item.image, width: item.imageSize, height: item.imageSize)),
            ],
          ),
        ),
      ),
    );
  }
}
