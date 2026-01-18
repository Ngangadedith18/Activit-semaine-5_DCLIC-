import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/redacteur.dart';

class DatabaseManager {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialisation DB
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'redacteurs.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
        ''');
      },
    );
  }

  // CREATE
  Future<void> insertRedacteur(Redacteur redacteur) async {
    final db = await database;
    await db.insert('redacteurs', redacteur.toMap());
  }

  // READ
  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('redacteurs');

    return maps.map((e) => Redacteur.fromMap(e)).toList();
  }

  // UPDATE
  Future<void> updateRedacteur(Redacteur redacteur) async {
    final db = await database;
    await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  // DELETE
  Future<void> deleteRedacteur(int id) async {
    final db = await database;
    await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
