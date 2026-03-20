import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/user.dart';

class DatabaseHelper {
  //Cần chỉnh sửa database thì có thể đổi _databaseName để nó tạo db mới
  //(Sẽ gọi hàm _onCreate để reset db về thiết lập ban đầu)

  static const _databaseName = 'sp26studentcode_4.db';
  static const _userTableName = 'users';
  static const _productTableName = 'artworks';

  static const _databaseVersion = 1;

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabases();
    return _database!;
  }

  Future<Database> _initDatabases() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    print('Database $_databaseName is being saved to: $path');

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Bảng ACCOUNT
    await db.execute('''
    CREATE TABLE $_userTableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT NOT NULL UNIQUE,
      email TEXT NOT NULL,
      password TEXT NOT NULL,
      createdAt TEXT NOT NULL
    )
    ''');
    await db.execute('''
    CREATE TABLE $_productTableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      artist TEXT NOT NULL,
      year INTEGER NOT NULL,
      category TEXT NOT NULL,
      description TEXT NOT NULL,
      createdBy INTEGER NOT NULL,
      FOREIGN KEY(createdBy) REFERENCES $_userTableName (id)
    )
    ''');

    // Gọi hàm Load dữ liệu cho sẵn
    // KHÔNG ĐẢM BẢO HOẠT ĐỘNG CHO MỌI TRƯỜNG HỢP
    await loadInitialData(db);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;

    final resultSet = await db.query(
      _userTableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultSet.isEmpty) return null;
    return User.fromJson(resultSet.first);
  }

  Future<User?> getUserByUsernameAndPassword(
    String username,
    String password,
  ) async {
    final db = await database;

    final resultSet = await db.query(
      _userTableName,
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (resultSet.isEmpty) return null;
    return User.fromJson(resultSet.first);
  }

  Future<User?> insert(User user) async {
    final db = await database;

    try {
      final id = await db.insert(_userTableName, user.toJson());

      if (id > 0) {
        return User(
          id: id,
          username: user.username,
          email: user.email,
          password: user.password,
          createdAt: user.createdAt,
        );
      }

      print('Fail to perform insertExpenseRecord');
    } catch (e) {
      print('An error occurred during insertExpenseRecord: $e');
    }
    return null;
  }

  Future<bool> isUsernameExists(String username) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _userTableName,
      where: 'username = ?',
      whereArgs: [username],
    );
    return maps.isNotEmpty;
  }

  Future<List<Product>> getProductList() async {
    final db = await database;
    final maps = await db.query(_productTableName);
    print(maps);
    return maps.map((record) => Product.fromJson(record)).toList();
  }

  Future<Product?> getProductById(int id) async {
    final db = await database;
    final maps = await db.query(
      _productTableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isEmpty ? null : Product.fromJson(maps.first);
  }

  Future<Product?> insertProduct(Product product) async {
    final db = await database;
    final id = await db.insert(_productTableName, product.toJson());
    if (id > 0) {
      return Product(
        id: id,
        title: product.title,
        artist: product.artist,
        year: product.year,
        category: product.category,
        description: product.description,
        createdBy: product.createdBy,
      );
    }
    return null;
  }

  Future<bool> deleteProduct(int id) async {
    final db = await database;
    final rowsAffected = await db.delete(
      _productTableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    return rowsAffected > 0;
  }

  Future<Product?> updateProduct(Product product) async {
    final db = await database;
    final rowsAffected = await db.update(
      _productTableName,
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );

    if (rowsAffected > 0) {
      return product;
    }
    return null;
  }

  //Load dữ liệu cho sẵn
  //Chỉ hoạt đống nếu dữ liệu cho sẵn ở dạng json
  //Cần tạo tên bảng, tên cột giống y xì trong dữ liệu mẫu
  Future<void> loadInitialData(Database db) async {
    //Chuyển json từ dạng String sang Object
    final jsonData = await decodeJson();

    for (final entry in jsonData.entries) {
      final tableName = entry.key;
      final values = entry.value;
      for (final value in values) {
        await db.insert(tableName, value);
      }
    }
  }

  //Chuyển json từ dạng String sang Object
  Future<Map<String, dynamic>> decodeJson() async {
    // Trong trường hợp đề yêu cầu PHẢI đọc file để lấy dữ liệu
    // final String jsonString = await rootBundle.loadString('assets/dataSample.txt');

    // Nếu ko có bắt buộc gì thì copy paste dữ liệu mẫu vô cái jsonString này
    final String jsonString = '''
    {
  "users": [
    {
      "id": 1,
      "username": "admin",
      "email": "admin@gallery.com",
      "password": "123456",
      "createdAt": "2026-01-10"
    },
    {
      "id": 2,
      "username": "artist01",
      "email": "artist01@gallery.com",
      "password": "123456",
      "createdAt": "2026-01-12"
    }
  ],
  "artworks": [
    {
      "id": 1,
      "title": "Starry Night",
      "artist": "Vincent van Gogh",
      "year": 1889,
      "category": "Abstract",
      "description": "A famous Abstract of a swirling night sky over a small town.",
      "createdBy": 1
    },
    {
      "id": 2,
      "title": "Mona Lisa",
      "artist": "Leonardo da Vinci",
      "year": 1503,
      "category": "Abstract",
      "description": "A portrait Abstract known for the subject's mysterious smile.",
      "createdBy": 1
    },
    {
      "id": 3,
      "title": "The Persistence of Memory",
      "artist": "Salvador Dali",
      "year": 1931,
      "category": "Abstract",
      "description": "A surreal Abstract featuring melting clocks.",
      "createdBy": 1
    },
    {
      "id": 4,
      "title": "The Thinker",
      "artist": "Auguste Rodin",
      "year": 1902,
      "category": "Realism",
      "description": "A bronze Realism representing philosophy and deep thought.",
      "createdBy": 1
    },
    {
      "id": 5,
      "title": "The Scream",
      "artist": "Edvard Munch",
      "year": 1893,
      "category": "Abstract",
      "description": "An expressionist Abstract showing anxiety and fear.",
      "createdBy": 1
    },
    {
      "id": 6,
      "title": "Girl with a Pearl Earring",
      "artist": "Johannes Vermeer",
      "year": 1665,
      "category": "Abstract",
      "description": "A famous portrait sometimes called the Dutch Mona Lisa.",
      "createdBy": 2
    },
    {
      "id": 7,
      "title": "David",
      "artist": "Michelangelo",
      "year": 1504,
      "category": "Realism",
      "description": "A marble statue representing the biblical hero David.",
      "createdBy": 2
    },
    {
      "id": 8,
      "title": "The Kiss",
      "artist": "Gustav Klimt",
      "year": 1908,
      "category": "Abstract",
      "description": "A symbolist Abstract representing love and intimacy.",
      "createdBy": 2
    },
    {
      "id": 9,
      "title": "Campbell's Soup Cans",
      "artist": "Andy Warhol",
      "year": 1962,
      "category": "Landscape",
      "description": "A famous Landscape work representing consumer culture.",
      "createdBy": 2
    },
    {
      "id": 10,
      "title": "Balloon Dog",
      "artist": "Jeff Koons",
      "year": 1994,
      "category": "Realism",
      "description": "A shiny Realism resembling a balloon animal.",
      "createdBy": 2
    }
  ]
}
    ''';

    return await json.decode(jsonString);
  }
}
