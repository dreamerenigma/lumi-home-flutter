import 'package:flutter_svg/svg.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/widgets/lists/plant_history_list.dart';
import 'package:lumi_home/features/plants/widgets/lists/plant_suggestion_list.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final List<UserPlantModel> userPlants;
  final List<PlantModel> allPlants;

  const SearchScreen({
    super.key,
    required this.controller,
    required this.userPlants,
    required this.allPlants,
    this.onChanged,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String get query => widget.controller.text.trim().toLowerCase();

  Map<String, PlantModel> get plantsById => {
    for (final plant in widget.allPlants) plant.id: plant,
  };

  List<UserPlantModel> get historyResults {
    if (query.isEmpty) return widget.userPlants;

    return widget.userPlants.where((userPlant) {
      final plant = plantsById[userPlant.plantId];

      if (plant == null) return false;

      return plant.name.toLowerCase().contains(query) || plant.latinName.toLowerCase().contains(query);
    }).toList();
  }

  List<PlantModel> get suggestedResults {
    final historyIds = widget.userPlants.map((userPlant) => userPlant.plantId).toSet();

    return widget.allPlants.where((plant) {
      final matchesQuery = plant.name.toLowerCase().contains(query) || plant.latinName.toLowerCase().contains(query);
      final notInHistory = !historyIds.contains(plant.id);

      return matchesQuery && notInHistory;
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    widget.onChanged?.call(value);
  }

  void _clearSearch() {
    widget.controller.clear();
    _onSearchChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final hasHistoryResults = historyResults.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(color: AppColors.greenCardDark, borderRadius: BorderRadius.circular(35)),
                      child: TextSelectionTheme(
                        data: TextSelectionThemeData(
                          cursorColor: AppColors.primary,
                          selectionColor: AppColors.primary.withAlpha(77),
                          selectionHandleColor: AppColors.primary,
                        ),
                        child: TextField(
                          controller: widget.controller,
                          autofocus: true,
                          onChanged: _onSearchChanged,
                          textInputAction: TextInputAction.search,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(color: context.isDarkMode ? AppColors.white : AppColors.black, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                          decoration: InputDecoration(
                            hintText: 'Поиск растений',
                            hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                            prefixIcon: Icon(Icons.search, size: 23, color: AppColors.darkGrey),
                            suffixIcon: query.isNotEmpty ? IconButton(onPressed: _clearSearch, icon: Icon(Icons.close, size: 20, color: AppColors.darkGrey)) : null,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.only(left: 8, right: 8, top: 6),
                            prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Text('Отмена', style: TextStyle(color: AppColors.primary, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ScrollConfiguration(
                behavior: NoGlowScrollBehavior(),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  children: [
                    if (query.isEmpty || hasHistoryResults) ...[
                      Text('В истории фото', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      PlantHistoryList(userPlants: historyResults, plantsById: plantsById),
                    ] else ...[
                      _buildEmptyHistory(),
                      const SizedBox(height: 16),
                      Text('Другие подходящие растения', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      PlantSuggestionList(plants: suggestedResults),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          SvgPicture.asset(AppVectors.emptyPlant, width: 80, height: 80),
          const SizedBox(height: 16),
          Text(
            'В истории фото нет подходящих растений',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
