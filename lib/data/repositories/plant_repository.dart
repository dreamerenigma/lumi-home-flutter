import 'package:lumi_home/features/plants/models/plant_model.dart';

abstract class PlantRepository {
  Future<List<PlantModel>> getPlants({
    int page = 1,
    int limit = 20,
    String? search,
  });

  Future<PlantModel?> getPlantById(String id);
}
