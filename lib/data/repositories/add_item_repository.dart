import 'dart:convert';
import 'package:flutter/services.dart';
import '../../features/add/models/brand_model.dart';
import '../../features/add/models/item_model.dart';
import '../config/item_categories.dart';

class AddItemRepository {
  Future<List<BrandModel>> loadBrands(String type) async {
    final jsonPath = 'assets/data/$type/brands.json';
    final jsonString = await rootBundle.loadString(jsonPath);
    final List data = json.decode(jsonString);

    return data.map((e) => BrandModel.fromJson(e)).toList();
  }

  Future<List<ItemModel>> loadItems(String type) async {
    final jsonPath = categoryJsonPaths[type];
    if (jsonPath == null) return [];

    final jsonString = await rootBundle.loadString(jsonPath);
    final List dataList = json.decode(jsonString);

    final dbType = itemCategories.firstWhere((c) => c.type == type).dbType;

    List<ItemModel> items = [];

    for (var brandData in dataList) {
      final brandType = brandData['type'] ?? '';
      if (brandType != dbType) continue;

      final brandId = brandData['id'] ?? '';
      final brandImage = brandData['image'] ?? '';

      final List allItems = brandData['items'] ?? [];
      for (var i in allItems) {
        items.add(ItemModel(
          id: '${brandId}_${i['id']}',
          name: i['name'] ?? '',
          brandId: brandId,
          image: i['image'] ?? brandImage,
          isPopular: i['isPopular'] ?? false,
        ));
      }
    }

    return items;
  }

  Future<List<ItemModel>> getItemsByBrand(String type, String brandId) async {
    final items = await loadItems(type);

    return items.where((i) => i.brandId == brandId).toList();
  }

  Future<List<ItemModel>> getPopularItemsByBrand(String type, String brandId) async {
    final items = await loadItems(type);

    return items.where((i) => i.brandId == brandId && i.isPopular).toList();
  }
}
