import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// DatabaseHelper handles all user-related database operations for signup and login.
class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Returns the database instance, initializing it if necessary.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('users.db');
    return _database!;
  }

  /// Initializes the database and creates the users table if it doesn't exist.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fullName TEXT NOT NULL,
            phone TEXT,
            email TEXT NOT NULL UNIQUE,
            address TEXT,
            password TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Inserts a new user into the database (for signup).
  /// Returns the inserted row id.
  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    return await db.insert('users', user);
  }

  /// Retrieves a user by email and password (for login).
  /// Returns the user map if found, otherwise null.
  Future<Map<String, dynamic>?> getUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Checks if a user with the given email already exists.
  Future<bool> emailExists(String email) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  /// Retrieves a user by their ID.
  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  /// Updates a user's information by their ID.
  /// Expects a map with at least the 'id' key and any fields to update.
  Future<int> updateUser(Map<String, dynamic> user) async {
    final db = await instance.database;
    final id = user['id'];
    final updateMap = Map<String, dynamic>.from(user)..remove('id');
    return await db.update(
      'users',
      updateMap,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Closes the database.
  Future close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
