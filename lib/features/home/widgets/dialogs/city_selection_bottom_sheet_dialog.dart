import 'dart:developer';
import 'package:lumi_home/common/widgets/dividers/custom_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/features/weather/models/city_model.dart';
import 'package:lumi_home/features/weather/services/city_service.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

Future<CityModel?> showCitySelection(BuildContext context, {String? countryCode}) {
  return showModalBottomSheet<CityModel>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: AppColors.transparent,
    builder: (context) {
      return CitySelectionBottomSheet(countryCode: countryCode);
    },
  );
}

class CitySelectionBottomSheet extends StatefulWidget {
  final String? countryCode;

  const CitySelectionBottomSheet({
    super.key,
    this.countryCode,
  });

  @override
  State<CitySelectionBottomSheet> createState() => _CitySelectionBottomSheetState();
}

class _CitySelectionBottomSheetState extends State<CitySelectionBottomSheet> {
  late final List<String> cities;
  final TextEditingController searchController = TextEditingController();
  final CityService cityService = CityService();
  List<CityModel> searchResults = [];
  bool isSearching = false;
  bool isSelectingCity = false;
  int searchRequestId = 0;

  bool get hasSearchQuery => searchController.text.trim().length >= 2;
  int get cityCount => hasSearchQuery ? searchResults.length : cities.length;

  @override
  void initState() {
    super.initState();
    cities = cityService.getPopularCities(widget.countryCode);
  }

  @override
  void dispose() {
    searchController.dispose();
    cityService.dispose();
    super.dispose();
  }

  void selectSearchResult(CityModel city) {
    Navigator.pop(context, city);
  }

  Future<void> searchCities(String query) async {
    final requestId = ++searchRequestId;

    if (query.trim().length < 2) {
      setState(() {
        searchResults = [];
        isSearching = false;
      });
      return;
    }

    setState(() {
      isSearching = true;
    });

    try {
      final results = await cityService.searchCities(query, countryCode: widget.countryCode);

      if (!mounted || requestId != searchRequestId) return;

      setState(() {
        searchResults = results;
        isSearching = false;
      });
    } catch (e) {
      if (!mounted || requestId != searchRequestId) return;

      setState(() {
        searchResults = [];
        isSearching = false;
      });

      log('City search error: $e');
    }
  }

  Future<void> selectCity(String cityName) async {
    if (isSelectingCity) return;

    setState(() {
      isSelectingCity = true;
    });

    try {
      final city = await cityService.getCityByName(
        cityName,
        countryCode: widget.countryCode,
      );

      if (!mounted) return;

      if (city == null) {
        setState(() {
          isSelectingCity = false;
        });
        return;
      }

      Navigator.pop(context, city);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSelectingCity = false;
      });

      log('City selection error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.95),
        decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: const BorderRadius.vertical(top: Radius.circular(25))),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(
                height: 32,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text('Выберите город', style: TextStyle(fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(color: AppColors.softNight, shape: BoxShape.circle),
                          child: const Icon(Icons.close_rounded, size: 25, color: AppColors.white,),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                height: 48,
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: AppColors.primary,
                    selectionColor: AppColors.primary.withAlpha((0.3 * 255).toInt()),
                    selectionHandleColor: AppColors.primary,
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: searchCities,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      hintText: 'Введите название города',
                      hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                      prefixIcon:  Icon(Icons.search_rounded, size: 22, color: AppColors.darkGrey),
                      filled: true,
                      fillColor: AppColors.softNight,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(35), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(35), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(35),borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Распространенные города',style: TextStyle(color: AppColors.buttonDisabled, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: isSearching || isSelectingCity
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : cityCount == 0
                    ? Center(child: Text('Город не найден', style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400)))
                    : ScrollConfiguration(
                        behavior: NoGlowScrollBehavior(),
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: cityCount,
                          separatorBuilder: (context, index) {
                            return const CustomDivider(indent: 0, endIndent: 0, left: 0, right: 0, top: 5, bottom: 5, color: AppColors.softNight);
                          },
                          itemBuilder: (context, index) {
                            final isSearch = hasSearchQuery;
                            final cityName = isSearch ? searchResults[index].name : cities[index];

                            return Material(
                              color: AppColors.transparent,
                              child: InkWell(
                                onTap: () {
                                  if (isSearch) {
                                    selectSearchResult(searchResults[index]);
                                  } else {
                                    selectCity(cityName);
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.location_on, size: 25, color: AppColors.grey),
                                      const SizedBox(width: 12),
                                      Expanded(child: Text(cityName, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400))),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
