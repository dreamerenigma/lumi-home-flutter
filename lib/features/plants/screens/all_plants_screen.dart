import 'package:flutter_svg/svg.dart';
import 'package:lumi_home/data/popular_plants_data.dart';
import 'package:lumi_home/features/personalization/widgets/dialogs/tools_bottom_dialog.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/utils/widgets/dividers/logo_divider.dart';
import 'package:lumi_home/features/utils/widgets/scrolls/no_glow_scroll_behavior.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';
import 'package:lumi_home/utils/constants/app_vectors.dart';
import 'package:material_ui/material_ui.dart';

class AllPlantsScreen extends StatefulWidget {
  final List<PlantModel> allPlants;
  final List<UserPlantModel> userPlants;
  final VoidCallback? onSuggestPlant;

  const AllPlantsScreen({
    super.key,
    required this.allPlants,
    required this.userPlants,
    this.onSuggestPlant,
  });

  @override
  State<AllPlantsScreen> createState() => _AllPlantsScreenState();
}

class _AllPlantsScreenState extends State<AllPlantsScreen> {
  final TextEditingController searchController = TextEditingController();
  String query = '';

  List<PlantModel> get filteredPlants {
    if (query.trim().isEmpty) return widget.allPlants;

    final searchQuery = query.trim().toLowerCase();

    return widget.allPlants.where((plant) {
      return plant.name.toLowerCase().contains(searchQuery) || plant.latinName.toLowerCase().contains(searchQuery);
    }).toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      query = value;
    });
  }

  void _onSearchSubmitted(String value) {
    FocusScope.of(context).unfocus();
  }

  void _clearSearch() {
    searchController.clear();
    setState(() {
      query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final plants = filteredPlants;
    final isSearching = query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios_new_rounded, size: 23, color: AppColors.white)),
                  const SizedBox(width: 14),
                  Text('Все растения', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w400)),
                  const Spacer(),
                  GestureDetector(
                    child: const Icon(Icons.more_vert_rounded, size: 25, color: AppColors.white),
                    onTap: () {
                      showToolsBottomDialog(context);
                    },
                  ),
                ],
              ),
              SizedBox(height: 25),
              Container(
                height: 42,
                decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(35)),
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: AppColors.primary,
                    selectionColor: AppColors.primary.withAlpha(77),
                    selectionHandleColor: AppColors.primary,
                  ),
                  child: TextField(
                    controller: searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: _onSearchSubmitted,
                    textInputAction: TextInputAction.search,
                    textCapitalization: TextCapitalization.sentences,
                    style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                    decoration: InputDecoration(
                      hintText: 'Поиск руководств по уходу',
                      hintStyle: TextStyle(color: AppColors.darkGrey, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w400),
                      prefixIcon: Icon(Icons.search, size: 23, color: AppColors.darkGrey),
                      suffixIcon: query.isNotEmpty ? IconButton(onPressed: _clearSearch, icon: Icon(Icons.close_rounded, size: 20, color: AppColors.darkGrey)) : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(top: 4),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Expanded(child: isSearching ? plants.isEmpty ? _buildEmptySearch() : _buildPlantsList(plants) : _buildSections()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 20),
          SvgPicture.asset(AppVectors.emptyPlant, width: 110, height: 110),
          const SizedBox(height: 25),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 45),
            child: Text(
              'Нет растений с таким названием. Попробуйте ещё раз или предложите растения для добавления.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: widget.onSuggestPlant ?? () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Предложение растения пока недоступно')));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.greenColorDark,
                foregroundColor: AppColors.black,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
                side: BorderSide.none,
              ),
              child: Text('Предложить растение', style: TextStyle(fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantsList(List<PlantModel> plants) {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: plants.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final plant = plants[index];

          return _buildPlantCard(plant);
        },
      ),
    );
  }

  Widget _buildPlantCard(PlantModel plant) {
    return Container(
      height: 90,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.youngNight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(plant.image, width: 70, height: 70, fit: BoxFit.cover)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 5),
                Text(
                  plant.latinName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.grey, fontSize: AppSizes.fontSizeSm, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSections() {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Text('Мои растения', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          _buildPlantsCard(userPlants: widget.userPlants, allPlants: widget.allPlants),
          const SizedBox(height: 28),
          Text('Популярные растения', style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeLg, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          _buildPopularPlantsGrid(),
          const SizedBox(height: 25),
          const LogoDivider(),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildPlantsCard({required List<UserPlantModel> userPlants, required List<PlantModel> allPlants}) {
    final plantsById = {
      for (final plant in allPlants) plant.id: plant,
    };

    final plants = userPlants.map((userPlant) => plantsById[userPlant.plantId]).whereType<PlantModel>().toList();

    if (plants.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: plants.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final plant = plants[index];

          return SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  Expanded(child: Image.asset(plant.image, width: double.infinity, fit: BoxFit.cover)),
                  Container(
                    width: double.infinity,
                    height: 42,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    color: AppColors.youngNight,
                    child: Text(
                      plant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPopularPlantsGrid() {
    return ScrollConfiguration(
      behavior: NoGlowScrollBehavior(),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: popularPlants.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 170),
        itemBuilder: (context, index) {
          final plant = popularPlants[index];

          return ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              children: [
                Expanded(child: Image.asset(plant.image, width: double.infinity, fit: BoxFit.cover)),
                Container(
                  width: double.infinity,
                  height: 42,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  color: AppColors.youngNight,
                  child: Text(
                    plant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeMd, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
