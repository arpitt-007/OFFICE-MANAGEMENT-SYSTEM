import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBrpHelper {
  static final DBrpHelper instance = DBrpHelper._privateConstructor();
  static Database? _database;

  DBrpHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('company_balance_sheet.db');
    return _database!;
  }

  Future<Database> _initDB(String path) async {
    const dbPath =
        r'E:\PROJECT I\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases';
    final String dbLocation = join(dbPath, path);
    print('Database Path: $dbPath');
    return await openDatabase(dbLocation, version: 1);
  }

  // Fetch balance sheet data for a specific user
  Future<Map<String, dynamic>?> getBalanceSheet(String clientId) async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      'balance_sheet',
      where: 'client_Id = ?',
      whereArgs: [clientId],
    );
    print('Fetched data: $results');
    if (results.isNotEmpty) {
      return results.first; // Return the first result if available
    }
    return null; // Return null if no record found for the username
  }
}
