import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/add/models/brand_model.dart';
import '../../features/add/models/item_model.dart';
import '../../features/personalization/models/user_model.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> getDatabase() async {
    if (_db != null) return _db!;

    final path = join(await getDatabasesPath(), 'app.db');
    // await deleteDatabase(path);

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user(
            id TEXT PRIMARY KEY,
            email TEXT,
            name TEXT,
            profilePicture TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE brands(
            id TEXT NOT NULL,
            name TEXT,
            image TEXT,
            type TEXT NOT NULL,
            isPopular INTEGER,
            PRIMARY KEY (id, type)
          )
        ''');

        await db.execute('''
          CREATE TABLE items(
            id TEXT PRIMARY KEY,
            name TEXT,
            image TEXT,
            brandId TEXT,
            type TEXT,
            isPopular INTEGER
          )
        ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS brands');

          await db.execute('''
          CREATE TABLE brands(
            id TEXT NOT NULL,
            name TEXT,
            image TEXT,
            type TEXT NOT NULL,
            isPopular INTEGER,
            PRIMARY KEY (id, type)
          )
        ''');
        }
      },
    );

    return _db!;
  }

  /// ----------- User DB -----------
  static Future<void> insertUser(UserModel user) async {
    final db = await getDatabase();
    await db.insert('user', user.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<UserModel?> getUser() async {
    final db = await getDatabase();
    final maps = await db.query('user', limit: 1);
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  static Future<void> clearUser() async {
    final db = await getDatabase();
    await db.delete('user');
  }

  /// ----------- Brands DB -----------
  static Future<void> insertBrand(BrandModel brand) async {
    final db = await getDatabase();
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

  static Future<List<BrandModel>> getBrands(String type) async {
    final db = await getDatabase();
    final rows = await db.query('brands', where: 'type = ?', whereArgs: [type]);
    return rows.map((e) => BrandModel.fromJson(e)).toList();
  }

  /// ----------- Items DB -----------
  static Future<void> insertItem(ItemModel item, String type, {String? idPrefix}) async {
    final db = await getDatabase();

    await db.insert(
      'items',
      {
        'id': '${idPrefix ?? type}_${item.brandId}_${item.id}'.toLowerCase(),
        'name': item.name,
        'image': item.image,
        'brandId': item.brandId,
        'type': type,
        'isPopular': item.isPopular ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ItemModel>> getItems(String brandId, String type) async {
    final db = await getDatabase();
    final result = await db.query('items', where: 'brandId = ? AND type = ?', whereArgs: [brandId, type]);

    return result.map((e) => ItemModel.fromJson({
      'id': e['id'],
      'name': e['name'],
      'brandId': e['brandId'],
      'image': e['image'],
      'isPopular': e['isPopular'],
    })).toList();
  }
}
