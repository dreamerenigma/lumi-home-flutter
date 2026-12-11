import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/common/widgets/headers/app_screen_header.dart';
import 'package:lumi_home/features/personalization/widgets/items/country_list_item.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../utils/constants/app_colors.dart';
import '../../widgets/lists/country_list.dart';

class SelectLanguageScreen extends StatelessWidget {
  const SelectLanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(title: 'Выбор страны', trailing: const Icon(Icons.search, size: 25)),
            SizedBox(height: 10),
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(overscroll: false),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: countries.length,
                  separatorBuilder: (_, _) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 5, color: AppColors.dividerGreenDark),
                  ),
                  itemBuilder: (context, index) {
                    final country = countries[index];

                    return CountryListItem(country: country);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
