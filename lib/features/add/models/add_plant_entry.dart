import 'package:lumi_home/core/enum/planting_material_type.dart';

class AddPlantEntryModel {
  final String id;
  final String plantName;
  final String? variety;
  final String? image;
  final PlantingMaterialType materialType;
  final int quantity;
  final String? description;

  const AddPlantEntryModel({
    required this.id,
    required this.plantName,
    this.variety,
    this.image,
    required this.materialType,
    required this.quantity,
    this.description,
  });
}
