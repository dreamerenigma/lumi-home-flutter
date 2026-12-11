import 'package:material_ui/material_ui.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/screens/all_plants_screen.dart';
import 'package:lumi_home/utils/constants/app_colors.dart';
import 'package:lumi_home/utils/constants/app_sizes.dart';

class PlantsCard extends StatelessWidget {
  final List<UserPlantModel> userPlants;
  final List<PlantModel> allPlants;

  const PlantsCard({
    super.key,
    required this.userPlants,
    required this.allPlants,
  });

  @override
  Widget build(BuildContext context) {
    final plantsById = {for (final plant in allPlants) plant.id: plant};
    final plants = userPlants.map((userPlant) => plantsById[userPlant.plantId]).whereType<PlantModel>().toList();

    if (plants.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: plants.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          if (index == plants.length) {
            return _buildAllPlantsButton(context);
          }

          return _buildPlantItem(plants[index]);
        },
      ),
    );
  }

  Widget _buildPlantItem(PlantModel plant) {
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
              color: AppColors.greenCardDark,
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
  }

  Widget _buildAllPlantsButton(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Material(
            color: AppColors.transparent,
            child: InkWell(
              splashFactory: NoSplash.splashFactory,
              borderRadius: BorderRadius.circular(35),
              splashColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
              highlightColor: context.isDarkMode ? AppColors.youngNight : AppColors.grey,
              onTap: () => _openAllPlants(context),
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.greenColorDark, width: 1.5)),
                child: const Icon(Icons.arrow_forward_rounded, size: 30, color: AppColors.greenColorDark),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Увидеть все', textAlign: TextAlign.center, style: TextStyle(color: AppColors.white, fontSize: AppSizes.fontSizeSm, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _openAllPlants(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AllPlantsScreen(allPlants: allPlants, userPlants: userPlants)));
  }
}
