import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart'; 

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'pc_builder.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tạo bảng Users
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE, 
            password TEXT,
            fullname TEXT
          )
        ''');
        // Tạo bảng Saved Builds (Lưu cấu hình PC)
        await db.execute('''
          CREATE TABLE saved_builds(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            build_name TEXT,
            total_price REAL,
            components TEXT
          )
        ''');
      },
    );
  }

  // --- CHỨC NĂNG ĐĂNG KÝ ---
  Future<int> registerUser(User user) async {
    final db = await database;
    try {
      return await db.insert('users', user.toMap());
    } catch (e) {
      return -1; // Trả về -1 nếu lỗi (ví dụ trùng email)
    }
  }

  // --- CHỨC NĂNG ĐĂNG NHẬP ---
  Future<User?> loginUser(String email, String password) async {
    final db = await database;
    List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // --- CHỨC NĂNG LƯU CẤU HÌNH PC ---
  
  // 1. Lưu cấu hình mới
  Future<int> saveBuild(int userId, String buildName, double totalPrice, String componentsList) async {
    final db = await database;
    return await db.insert('saved_builds', {
      'user_id': userId,
      'build_name': buildName,
      'total_price': totalPrice,
      'components': componentsList, 
    });
  }

  // 2. Lấy danh sách cấu hình của User (MỚI THÊM)
  Future<List<Map<String, dynamic>>> getSavedBuilds(int userId) async {
    final db = await database;
    return await db.query(
      'saved_builds',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC', // Mới nhất lên đầu
    );
  }

  // 3. Xóa cấu hình (MỚI THÊM)
  Future<int> deleteBuild(int id) async {
    final db = await database;
    return await db.delete(
      'saved_builds',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}