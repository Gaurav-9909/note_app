import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/note.dart';

class DatabaseHelper {
  static DatabaseHelper? _databaseHelper; // Singleton instance
  static Database? _database; // Singleton database

  String noteTable = 'note_table';
  String colId = 'id';
  String colTitle = 'title';
  String colDescription = 'description';
  String colPriority = 'priority';
  String colDate = 'date';

  DatabaseHelper._createInstance();

  factory DatabaseHelper() {
    _databaseHelper ??= DatabaseHelper._createInstance();
    return _databaseHelper!;
  }

  Future<Database> get database async {
    _database ??= await initializeDatabase();
    return _database!;
  }

  // ✅ Initialize Database
  Future<Database> initializeDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = '${directory.path}/notes.db';

    var notesDatabase = await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
    );
    return notesDatabase;
  }

  // ✅ Create Table
  void _createDb(Database db, int newVersion) async {
    await db.execute('''
      CREATE TABLE $noteTable(
        $colId INTEGER PRIMARY KEY AUTOINCREMENT,
        $colTitle TEXT NOT NULL,
        $colDescription TEXT,
        $colPriority INTEGER,
        $colDate TEXT
      )
    ''');
  }

  // ✅ Insert Note
  Future<int> insertNote(Note note) async {
    Database db = await database;
    return await db.insert(noteTable, note.toMap());
  }

  // ✅ Update Note
  Future<int> updateNote(Note note) async {
    Database db = await database;
    return await db.update(
      noteTable,
      note.toMap(),
      where: '$colId = ?',
      whereArgs: [note.id],
    );
  }

  // ✅ Delete Note
  Future<int> deleteNote(int id) async {
    Database db = await database;
    return await db.delete(
      noteTable,
      where: '$colId = ?',
      whereArgs: [id],
    );
  }

  // ✅ Get Count
  Future<int> getCount() async {
    Database db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM $noteTable');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ✅ Get All Notes as List<Note>
  Future<List<Note>> getNoteList() async {
    Database db = await database;
    final List<Map<String, dynamic>> noteMapList =
    await db.query(noteTable, orderBy: '$colPriority ASC');

    return List.generate(noteMapList.length, (i) {
      return Note.fromMapObject(noteMapList[i]);
    });
  }
}
