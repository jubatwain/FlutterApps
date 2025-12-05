import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inventory_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    await db.execute('''
      CREATE TABLE inventory (
        id $idType,
        name $textType,
        category $textType,
        quantity $integerType,
        price $realType,
        description TEXT,
        dateAdded $textType,
        lastUpdated TEXT,
        minStockLevel $integerType
      )
    ''');
  }

  Future<String> create(InventoryItem item) async {
    final db = await instance.database;
    final id = item.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final itemWithId = item.copyWith(id: id);
    await db.insert('inventory', itemWithId.toMap());
    return id;
  }

  Future<InventoryItem?> read(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return InventoryItem.fromMap(maps.first);
    }
    return null;
  }

  Future<List<InventoryItem>> readAll() async {
    final db = await instance.database;
    const orderBy = 'dateAdded DESC';
    final result = await db.query('inventory', orderBy: orderBy);
    return result.map((json) => InventoryItem.fromMap(json)).toList();
  }

  Future<List<InventoryItem>> searchItems(String query) async {
    final db = await instance.database;
    final result = await db.query(
      'inventory',
      where: 'name LIKE ? OR category LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
    );
    return result.map((json) => InventoryItem.fromMap(json)).toList();
  }

  Future<List<InventoryItem>> getLowStockItems() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT * FROM inventory WHERE quantity <= minStockLevel',
    );
    return result.map((json) => InventoryItem.fromMap(json)).toList();
  }

  Future<int> update(InventoryItem item) async {
    final db = await instance.database;
    return db.update(
      'inventory',
      item.copyWith(lastUpdated: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await instance.database;
    return await db.delete(
      'inventory',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}