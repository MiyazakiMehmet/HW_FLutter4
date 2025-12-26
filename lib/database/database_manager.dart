import 'package:inventory_app/models/product.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseManager {
  factory DatabaseManager() => _instance;
  DatabaseManager._internal();
  static final DatabaseManager _instance = DatabaseManager._internal();
  static Database? _database;
  static const String tableName = 'products';
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'products.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        barcodeNo TEXT PRIMARY KEY,
        productName TEXT NOT NULL,
        category TEXT NOT NULL,
        unitPrice REAL NOT NULL,
        taxRate INTEGER NOT NULL,
        price REAL NOT NULL,
        stockInfo INTEGER
      )
    ''');
  }
  Future<String> insertProduct(Product product) async {
    final db = await database;
    final existingProduct = await getProductByBarcode(product.barcodeNo);
    if (existingProduct != null) {
      throw Exception(
        'Product with this barcode ${product.barcodeNo} already exists!',
      );
    }
    await db.insert(
      tableName,
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return product.barcodeNo;
  }
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      orderBy: 'productName ASC',
    );
    return List.generate(maps.length, (i) {
      return Product.fromMap(maps[i]);
    });
  }
  Future<Product?> getProductByBarcode(String barcodeNo) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'barcodeNo = ?',
      whereArgs: [barcodeNo],
      limit: 1,
    );
    if (maps.isEmpty) {
      return null;
    }
    return Product.fromMap(maps.first);
  }
  Future<int> updateProduct(Product product) async {
    final db = await database;
    final result = await db.update(
      tableName,
      product.toMap(),
      where: 'barcodeNo = ?',
      whereArgs: [product.barcodeNo],
    );
    return result;
  }
  Future<int> deleteProduct(String barcodeNo) async {
    final db = await database;
    final result = await db.delete(
      tableName,
      where: 'barcodeNo = ?',
      whereArgs: [barcodeNo],
    );
    return result;
  }
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
  Future<void> deleteAllProducts() async {
    final db = await database;
    await db.delete(tableName);
  }
  Future<int> getProductCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $tableName'),
    );
    return count ?? 0;
  }
}
