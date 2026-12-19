import 'item.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final instance = DatabaseHelper._();
  DatabaseHelper._();
  Database? _db;

  Future<Database> get db async {
    return _db ??= await openDatabase(
      join(await getDatabasesPath(), 'passwords_manager.db'),
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          username TEXT,
          password TEXT,
          status TEXT,
          tipe TEXT
        )
      '''),
    );
  }

  Future<List<Item>> readAll() async {
    final rows = await (await db).query('items', orderBy: 'name COLLATE NOCASE');
    return rows.map(Item.fromMap).toList();
  }

  Future<void> create(Item item) async =>
      (await db).insert('items', item.toMap());

  Future<void> update(Item item) async => (await db).update(
        'items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );

  Future<void> delete(int id) async =>
      (await db).delete('items', where: 'id = ?', whereArgs: [id]);
}