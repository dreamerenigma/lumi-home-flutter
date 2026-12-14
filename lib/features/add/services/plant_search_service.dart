import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lumi_home/features/plants/constants/plant_aliases.dart';
import 'package:lumi_home/features/plants/models/plant_model.dart';
import 'package:lumi_home/features/plants/models/plant_botanical_info_model.dart';
import 'package:lumi_home/utils/constants/app_links.dart';

class PlantSearchService {
  final http.Client _client;

  PlantSearchService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<PlantModel>> searchPlants(String query, {int limit = 20}) async {
    final normalizedQuery = query.trim();

    if (normalizedQuery.length < 2) {
      return [];
    }

    final searchQueries = PlantAliases.getSearchQueries(normalizedQuery);
    final plants = <String, PlantModel>{};

    for (final searchQuery in searchQueries) {
      final uri = Uri.parse('${AppLinks.gbifUrl}/species/search').replace(
        queryParameters: {
          'q': searchQuery,
          'limit': limit.toString(),
          'status': 'ACCEPTED',
        },
      );

      final response = await _client.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        continue;
      }

      final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> results = data['results'] ?? [];

      for (final json in results.whereType<Map<String, dynamic>>()) {
        if (json['kingdom']?.toString().toLowerCase() != 'plantae') {
          continue;
        }

        final plant = PlantModelMapper.fromGbifJson(json);

        if (plant.id.isNotEmpty) {
          plants.putIfAbsent(plant.id, () => plant);
        }
      }
    }

    return plants.values.take(limit).toList();
  }

  void dispose() {
    _client.close();
  }

  Future<String?> getPlantImage(String taxonId) async {
    final uri = Uri.parse('${AppLinks.gbifUrl}/species/$taxonId/media').replace(queryParameters: {'limit': '5'});
    final response = await _client.get(uri, headers: {'Accept': 'application/json'}).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      return null;
    }

    final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> results = data['results'] ?? [];

    for (final item in results) {
      if (item is! Map<String, dynamic>) continue;

      final type = item['type']?.toString();
      final identifier = item['identifier']?.toString();

      if (type == 'StillImage' && identifier != null && identifier.isNotEmpty) {
        return identifier;
      }
    }

    return null;
  }
}

class PlantModelMapper {
  static PlantModel fromGbifJson(Map<String, dynamic> json) {
    final scientificName = json['scientificName']?.toString() ?? '';
    final commonName = json['vernacularName']?.toString();

    return PlantModel(
      id: json['key']?.toString() ?? '',
      name: commonName?.isNotEmpty == true ? commonName! : (json['canonicalName']?.toString() ?? scientificName),
      latinName: scientificName,
      image: '',
      images: const [],
      botanicalInfo: PlantBotanicalInfoModel(
        genus: json['genus']?.toString() ?? '',
        family: json['family']?.toString() ?? '',
        order: json['order']?.toString() ?? '',
        plantClass: json['class']?.toString() ?? '',
        type: json['rank']?.toString() ?? '',
        alsoKnownAs: commonName ?? '',
      ),
    );
  }
}
