import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  // get the local database
  Future<Database> get database async {
    _database ??= await _initDatabase(); //initialise if null
    return _database!;
  }

  // initialse SQLite database
  Future<Database> _initDatabase() async {
    //in device db directory combain db file name
    final path = join(
      await getDatabasesPath(),
      'unimate.db',
    );

    //open db if not available create
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  // create assignments table
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE assignments (
        localId INTEGER PRIMARY KEY AUTOINCREMENT,
        serverId TEXT,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        moduleName TEXT,
        description TEXT,
        startDate TEXT,
        deadline TEXT,
        targetFinishDate TEXT,
        status TEXT,
        priority TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        totalTasks INTEGER DEFAULT 0,
        doneTasks INTEGER DEFAULT 0,
        syncStatus TEXT NOT NULL DEFAULT 'synced',
        UNIQUE(userId, serverId)
      )
    ''');
  }
}