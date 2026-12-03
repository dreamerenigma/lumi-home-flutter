import 'package:lumi_home/features/plants/models/plant_botanical_info_model.dart';

class PlantModel {
  final String id;
  final String name;
  final String latinName;
  final String image;
  final List<String> images;
  final PlantBotanicalInfoModel? botanicalInfo;

  const PlantModel({
    required this.id,
    required this.name,
    required this.latinName,
    required this.image,
    required this.images,
    this.botanicalInfo,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'],
      name: json['name'],
      latinName: json['latinName'],
      image: json['image'],
      images: List<String>.from(json['images'] ?? []),
      botanicalInfo: json['botanicalInfo'] != null ? PlantBotanicalInfoModel.fromJson(json['botanicalInfo']) : null,
    );
  }
}
