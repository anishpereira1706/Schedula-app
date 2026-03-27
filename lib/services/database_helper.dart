import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/teacher_model.dart';
import '../models/subject_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('schedula.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE archives (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          config_json TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE teachers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        teacher_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (teacher_id) REFERENCES teachers (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE archives (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        config_json TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE or UPDATE logic separated
  Future<void> upsertTeacher(Teacher teacher) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      int teacherId;
      if (teacher.id == null) {
        teacherId = await txn.insert('teachers', teacher.toMap());
      } else {
        teacherId = teacher.id!;
        await txn.update('teachers', teacher.toMap(), where: 'id = ?', whereArgs: [teacherId]);
        await txn.delete('subjects', where: 'teacher_id = ?', whereArgs: [teacherId]);
      }

      for (var subject in teacher.subjects) {
        await txn.insert('subjects', {'teacher_id': teacherId, 'name': subject.name});
      }
    });
  }

  Future<List<Teacher>> getAllTeachers() async {
    final db = await instance.database;
    final result = await db.query('teachers', orderBy: 'name');
    List<Teacher> teachers = [];
    for (var row in result) {
      final subData = await db.query('subjects', where: 'teacher_id = ?', whereArgs: [row['id']]);
      final subjects = subData.map((s) => Subject.fromMap(s)).toList();
      teachers.add(Teacher.fromMap(row, subjects));
    }
    return teachers;
  }

  Future<void> deleteTeacher(int id) async {
    final db = await instance.database;
    await db.delete('teachers', where: 'id = ?', whereArgs: [id]);
  }
}