import 'dart:convert';
import 'dart:developer';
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

    log('=== START SEED DATA ===');
    for (var category in itemCategories) {
      log('CATEGORY: ${category.type}');

      final folder = typeToFolder[category.type] ?? category.type;
      final path = 'assets/data/$folder/brands.json';

      log('Loading brands from: $path');

      final brandJson = await rootBundle.loadString('assets/data/$folder/brands.json');
      final List brandList = json.decode(brandJson);

      log('Brands loaded: ${brandList.length}');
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
    log('Loading items from: $jsonPath');

    final jsonString = await rootBundle.loadString(jsonPath);
    final List dataList = json.decode(jsonString);

    log('Brands in JSON: ${dataList.length}');

    for (var brandData in dataList) {
      final brandId = brandData['brandId'];
      final brandImage = brandData['image'];
      final itemsList = brandData['items'] ?? [];

      log('Processing brand: $brandId, items: ${itemsList.length}');

      for (var item in itemsList) {
        final itemId = '${type}_${brandId}_${item['id']}'.toLowerCase();
        final itemName = item['name'] ?? '';

        log('Inserting item: $itemName (id: $itemId)');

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
