import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pixel_projects.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
  CREATE TABLE projects (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    colors TEXT NOT NULL
  )
  ''');
  }

  String _encodeColors(List<Color> colors) {
    List<int> intColors = colors.map((c) => c.value).toList();
    return jsonEncode(intColors);
  }

  List<Color> decodeColors(String jsonString) {
    List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((c) => Color(c as int)).toList();
  }

  Future<int> saveProject(String name, List<Color> colors) async {
    final db = await instance.database;
    final data = {
      'name': name,
      'colors': _encodeColors(colors),
    };
    return await db.insert('projects', data);
  }

  Future<List<Map<String, dynamic>>> getAllProjects() async {
    final db = await instance.database;
    return await db.query('projects', orderBy: 'id DESC');
  }
}