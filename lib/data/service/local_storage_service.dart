import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalStorageService {
  final Database? _db;

  LocalStorageService(this._db);

  static final List<String> _webInMemoryFavorites = [];
  static String _backupToken = '';

  static Future<LocalStorageService> init() async {

    if (kIsWeb) {
      print("Running on Web: Skipping SQFlite entirely!");
      return LocalStorageService(null);
    }


    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'github_app.db');

    final database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT)
        ''');
        await db.execute('''
          CREATE TABLE favorite_users (username TEXT PRIMARY KEY)
        ''');
      },
    );

    return LocalStorageService(database);
  }


  Future<String?> getToken() async {
    if (_db == null) return null;
    final maps = await _db!.query('app_settings', columns: ['value'], where: 'key = ?', whereArgs: ['auth_token']);
    if (maps.isNotEmpty) return maps.first['value'] as String?;
    return null;
  }

  Future<void> saveToken(String token) async {
    if (_db == null) return;
    await _db!.insert('app_settings', {'key': 'auth_token', 'value': token}, conflictAlgorithm: ConflictAlgorithm.replace);
  }


  Future<bool> isFavorite(String username) async {
    if (_db == null) return false;
    final maps = await _db!.query('favorite_users', where: 'username = ?', whereArgs: [username]);
    return maps.isNotEmpty;
  }

  Future<void> toggleFavorite(String username) async {

    if (_db == null) {
      if (_webInMemoryFavorites.contains(username)) {
        _webInMemoryFavorites.remove(username);
        print("💔 Web Memory: Removed -> $username");
      } else {
        _webInMemoryFavorites.add(username);
        print("❤️ Web Memory: Added -> $username");
      }
      return;
    }

    try {
      final List<Map<String, dynamic>> maps = await _db!.query(
        'favorite_users',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (maps.isNotEmpty) {
        await _db!.delete('favorite_users', where: 'username = ?', whereArgs: [username]);
      } else {
        await _db!.insert('favorite_users', {'username': username}, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    } catch (e) {
      print("🚨 DB issue, falling back to Web Memory: $e");

      if (_webInMemoryFavorites.contains(username)) {
        _webInMemoryFavorites.remove(username);
      } else {
        _webInMemoryFavorites.add(username);
      }
    }
  }


  Future<List<String>> getFavoriteUsernames() async {
    if (_db == null) {
      return _webInMemoryFavorites;
    }

    try {
      final List<Map<String, dynamic>> maps = await _db!.query('favorite_users');
      return List.generate(maps.length, (i) => maps[i]['username'] as String);
    } catch (e) {

      return _webInMemoryFavorites;
    }
  }
}