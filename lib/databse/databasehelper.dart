import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {

  static Database? _database;

  static Future<Database> get database async {

    if (_database != null) return _database!;

    _database = await initDB();

    return _database!;
  }

  static Future<Database> initDB() async {

    String path = join(await getDatabasesPath(), 'mine_tags.db');

    return await openDatabase(
      path,
      version: 2,

      onCreate: (db, version) async {

        await db.execute('''
        CREATE TABLE locations(
          locationId INTEGER PRIMARY KEY,
          locationName TEXT
        )
        ''');

        await db.execute('''
CREATE TABLE users(
  userName TEXT PRIMARY KEY,
  password TEXT,
  outMsg TEXT
)
''');
      },
    );
  }
}