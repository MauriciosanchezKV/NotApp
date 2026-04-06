import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbService {
  static Database? _db;

  static Future<Database> getDb() async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      join(await getDatabasesPath(), 'notes.db'),
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT, text TEXT)',
        );
      },
      version: 1,
    );
    return _db!;
  }

  static Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await getDb();
    return await db.query('notes');
  }

  static Future<void> addNote(String text) async {
    final db = await getDb();
    await db.insert('notes', {'text': text});
  }
}
