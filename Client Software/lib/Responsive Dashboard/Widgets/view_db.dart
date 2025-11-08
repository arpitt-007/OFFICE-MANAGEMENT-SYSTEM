import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBvwHelper {
  static final DBvwHelper instance = DBvwHelper._();
  static Database? _database;

  DBvwHelper._();

  // Initialize and get the database
  Future<Database> get database async {
    if (_database != null) return _database!;

    // Initialize the database if it's not already initialized
    _database = await _initDatabase();
    return _database!;
  }

  // Function to initialize the SQLite database
  Future<Database> _initDatabase() async {
    final String path = await getDatabasesPath();
    return openDatabase(
      join(path, 'records.db'), // Database file name
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Create the database schema
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE input_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        income REAL,
        expenditure REAL,
        tax REAL,
        vat REAL,
        tds REAL,
        paymentDetails TEXT,
        remarks TEXT,
        clientId TEXT,
        timeStamp TEXT
      )
    ''');
  }

  // Insert data into the database
  Future<int> insertData(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('input_data', data);
  }

  // Fetch the latest user data based on timeStamp
  Future<Map<String, dynamic>?> fetchLatestUserData(String clientId) async {
    final db = await database;

    try {
      // Query the latest record for the given clientId
      final List<Map<String, dynamic>> result = await db.query(
        'input_data',
        where: 'clientId = ?',
        whereArgs: [clientId],
        orderBy: 'timeStamp DESC',
        limit: 1,
      );

      if (result.isNotEmpty) {
        print('Fetched Latest Data: ${result.first}');
        return result.first;
      } else {
        print('No data found for clientId: $clientId');
        return null;
      }
    } catch (e) {
      print('Error fetching latest user data: $e');
      return null;
    }
  }

  // Fetch all data for debugging purposes
  Future<List<Map<String, dynamic>>> fetchAllData() async {
    final db = await database;
    return await db.query('input_data');
  }

  // Delete data for a specific clientId
  Future<int> deleteDataByClientId(String clientId) async {
    final db = await database;
    return await db.delete(
      'input_data',
      where: 'clientId = ?',
      whereArgs: [clientId],
    );
  }

  // Delete all data in the table
  Future<int> deleteAllData() async {
    final db = await database;
    return await db.delete('input_data');
  }

  // Close the database
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
