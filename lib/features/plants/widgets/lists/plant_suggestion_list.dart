import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lumi_home/features/plants/widgets/cards/plant_card.dart';

class PlantSuggestionList extends StatelessWidget {
  final List<PlantModel> plants;

  const PlantSuggestionList({
    super.key,
    required this.plants,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: plants.map((plant) {
        return Padding(padding: const EdgeInsets.only(bottom: 12), child: PlantCard(plant: plant, compact: true, userPlant: null));
      }).toList(),
    );
  }
}
