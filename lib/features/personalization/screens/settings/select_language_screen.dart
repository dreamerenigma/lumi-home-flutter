import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../models/country_model.dart';
import '../../widgets/lists/country_list.dart';

class SelectLanguageScreen extends StatelessWidget {
  const SelectLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 20, top: 40, bottom: 12),
            child: SizedBox(
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      type: MaterialType.circle,
                      color: AppColors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                        highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
                        onTap: () => Get.back(),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back_ios_new_rounded, size: 24),
                        ),
                      ),
                    ),
                  ),
                  Center(
                    child: Text('Выбор страны', style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {},
                      child: const Icon(Icons.search, size: 28),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: const ScrollBehavior().copyWith(overscroll: false),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: countries.length,
                separatorBuilder: (_, _) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: const Divider(height: 1)),
                itemBuilder: (context, index) {
                  final country = countries[index];
                  return CountryListItem(country: country);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CountryListItem extends StatelessWidget {
  final Country country;

  const CountryListItem({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () {},
        hoverColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
        splashColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
        highlightColor: context.isDarkMode ? AppColors.softNight : AppColors.grey,
        mouseCursor: SystemMouseCursors.basic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: AppColors.transparent),
          child: Row(
            children: [
              Expanded(child: Text(country.name, style: TextStyle(fontSize: AppSizes.fontSizeLg))),
              SvgPicture.asset(country.flag, width: 32, height: 26, fit: BoxFit.cover),
            ],
          ),
        ),
      ),
    );
  }
}
