import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';

class LogoDivider extends StatelessWidget {
  const LogoDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: AppColors.dividerGreenDark)),
          const SizedBox(width: 16),
          SvgPicture.asset(context.isDarkMode ? AppVectors.logoGreen : AppVectors.logoLight, width: 38, height: 38),
          const SizedBox(width: 20),
          Expanded(child: Container(height: 1, color: AppColors.dividerGreenDark)),
        ],
      ),
    );
  }
}
