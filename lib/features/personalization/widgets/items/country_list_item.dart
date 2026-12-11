import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/personalization/models/country_model.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class CountryListItem extends StatelessWidget {
  final Country country;

  const CountryListItem({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        mouseCursor: SystemMouseCursors.basic,
        hoverColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        splashColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.foregroundPrimaryDark : AppColors.grey,
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.transparent),
          child: Row(
            children: [
              Expanded(child: Text(country.name, style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400))),
              SvgPicture.asset(country.flag, width: 32, height: 26, fit: BoxFit.cover),
            ],
          ),
        ),
      ),
    );
  }
}
