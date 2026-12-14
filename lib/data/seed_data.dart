import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import '../../features/add/models/brand_model.dart';
import '../utils/helpers/db_helper.dart';
import 'config/item_categories.dart';

class SeedData {
  static String categoryDbType(String type) {
    switch (type) {
      case 'lampVeg':
      case 'lampFlower':
        return 'light';
      default:
        return type.toLowerCase();
    }
  }

  static Future<void> loadInitialData() async {
    final db = await DBHelper.getDatabase();

    for (var category in itemCategories) {
      final folder = typeToFolder[category.type] ?? category.type;
      final brandJson = await rootBundle.loadString('assets/data/$folder/brands.json');
      final List brandList = json.decode(brandJson);

      for (var b in brandList) {
        final brand = BrandModel.fromJson(b);

        await db.insert(
          'brands',
          {
            'id': brand.id,
            'name': brand.name,
            'image': brand.image,
            'type': brand.type,
            'isPopular': brand.isPopular ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await insertItems(db: db, jsonPath: category.jsonPath, type: category.type);
    }
  }

  static Future<void> insertItems({required Database db, required String jsonPath, required String type}) async {
    final jsonString = await rootBundle.loadString(jsonPath);
    final List dataList = json.decode(jsonString);

    for (var brandData in dataList) {
      final brandId = brandData['brandId'];
      final brandImage = brandData['image'];
      final itemsList = brandData['items'] ?? [];

      for (var item in itemsList) {
        final itemId = '${type}_${brandId}_${item['id']}'.toLowerCase();
        final itemName = item['name'] ?? '';

        await db.insert(
          'items',
          {
            'id': itemId,
            'name': itemName,
            'image': item['image'] ?? brandImage,
            'brandId': brandId,
            'type': categoryDbType(type),
            'isPopular': (item['isPopular'] ?? false) ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }
}
