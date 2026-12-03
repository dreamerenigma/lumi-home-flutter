import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/user_plant_model.dart';
import 'package:lumi_home/features/plants/widgets/cards/plant_card.dart';
import 'package:material_ui/material_ui.dart';

class PlantHistoryList extends StatelessWidget {
  final List<UserPlantModel> userPlants;
  final Map<String, PlantModel> plantsById;

  const PlantHistoryList({
    super.key,
    required this.userPlants,
    required this.plantsById,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: userPlants.map((userPlant) {
        final plant = plantsById[userPlant.plantId];

        if (plant == null) {
          return const SizedBox.shrink();
        }

        return Padding(padding: EdgeInsets.only(bottom: 12), child: PlantCard(plant: plant, userPlant: userPlant));
      }).toList(),
    );
  }
}
