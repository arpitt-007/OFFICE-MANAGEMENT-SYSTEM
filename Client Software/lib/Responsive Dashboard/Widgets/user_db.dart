import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class DBHelper {
  // Singleton pattern
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();
  static Database? _database;

  // Initialize the database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('records.db');
    return _database!;
  }

  // Open the database and create the table if it doesn't exist
  Future<Database> _initDB(String path) async {
    const dbPath =
        r'C:\pendrive files\FINAL PROJECT\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases';
    final String dbLocation = join(dbPath, path);

    return await openDatabase(dbLocation, version: 1,
        onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE "input_data" (
          "id"	INTEGER,
          "income"	TEXT,
          "expenditure"	TEXT,
          "tax"	TEXT,
          "vat"	TEXT,
          "tds"	TEXT,
          "paymentDetails"	TEXT,
          "remarks"	TEXT,
          "timeStamp"	Text,
          "clientId"	INTEGER,
          PRIMARY KEY("id" AUTOINCREMENT),
          FOREIGN KEY("clientId") REFERENCES "input_data"("clientId")
        )
      ''');
    }, onUpgrade: (db, oldVersion, newVersion) async {
      // If you need to handle migrations (like altering the schema), you can do that here.
      // For example:
      if (oldVersion < 1) {
        await db.execute('''
          CREATE TABLE "input_data" (
            "id"	INTEGER,
            "income"	TEXT,
            "expenditure"	TEXT,
            "tax"	TEXT,
            "vat"	TEXT,
            "tds"	TEXT,
            "paymentDetails"	TEXT,
            "remarks"	TEXT,
            "timeStamp"	Text,
            "clientId"	INTEGER,
            PRIMARY KEY("id" AUTOINCREMENT),
            FOREIGN KEY("clientId") REFERENCES "input_data"("clientId")
          )
        ''');
      }
    });
  }

  // Fetch a specific user by username (to be used when a user logs in)
  Future<Map<String, dynamic>?> getUserByUsername(String clientId) async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      'input_data',
      where: 'clientId = ?',
      whereArgs: [clientId],
    );
    if (results.isNotEmpty) {
      return results.first; // Return the first match if found
    }
    return null; // Return null if no user found with that username
  }

  // Example of fetching user data after login
  Future<Map<String, dynamic>?> fetchUserDataAfterLogin(String clientId) async {
    return await getUserByUsername(clientId);
  }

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
}
