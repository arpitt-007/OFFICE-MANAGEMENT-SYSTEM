import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class ClientDBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initializeDatabase();
    return _database!;
  }

  static Future<Database> _initializeDatabase() async {
    const dbPath =
        r'E:\PROJECT I\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases';
    final path = join(dbPath, 'clients.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS clients (
            clientId INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            logoUrl TEXT,
            lastUpdated TEXT,
            profitLoss TEXT
          )
        ''');
      },
    );
  }

  static Future<List<Map<String, dynamic>>> fetchClients() async {
    final db = await database;
    return await db.query('clients');
  }

  static Future<void> addClient(String name, String logoUrl) async {
    final db = await database;
    await db.insert('clients', {
      'name': name,
      'logoUrl': logoUrl,
      'lastUpdated': DateTime.now().toIso8601String(),
      'profitLoss': '0',
    });
  }

  static Future<void> deleteClient(int clientId) async {
    final db = await database;
    await db.delete('clients', where: 'clientId = ?', whereArgs: [clientId]);
  }

  static Future<void> modifyClient(
      int clientId, String name, String logoUrl) async {
    final db = await database;
    final client = await db.query(
      'clients',
      where: 'clientId = ?',
      whereArgs: [clientId],
    );

    if (client.isNotEmpty) {
      final currentProfitLoss = client.first['profitLoss'];

      await db.update(
        'clients',
        {
          'name': name,
          'logoUrl': logoUrl,
          'lastUpdated': DateTime.now().toIso8601String(),
          'profitLoss': currentProfitLoss,
        },
        where: 'clientId = ?',
        whereArgs: [clientId],
      );
    }
  }
}

class EmployeeDBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initializeDatabase();
    return _database!;
  }

  static Future<Database> _initializeDatabase() async {
    final dbPath =
        r'E:\PROJECT I\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases';
    final path = join(dbPath, 'employees.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS employees (
            employeeId INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            position TEXT NOT NULL,
            salary REAL NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS tasks (
            taskId INTEGER PRIMARY KEY AUTOINCREMENT,
            employeeId INTEGER NOT NULL,
            taskDescription TEXT NOT NULL,
            taskDate TEXT NOT NULL,
            isDone INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (employeeId) REFERENCES employees(employeeId)
          )
        ''');
      },
    );
  }

  static Future<List<Map<String, dynamic>>> fetchEmployees() async {
    final db = await database;
    return await db.query('employees');
  }

  static Future<void> addEmployee(
      String name, String position, double salary) async {
    final db = await database;
    await db.insert('employees', {
      'name': name,
      'position': position,
      'salary': salary,
    });
  }

  static Future<void> modifyEmployee(
      int employeeId, String name, String position, double salary) async {
    final db = await database;
    await db.update(
      'employees',
      {
        'name': name,
        'position': position,
        'salary': salary,
      },
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
  }

  static Future<void> deleteEmployee(int employeeId) async {
    final db = await database;
    await db
        .delete('employees', where: 'employeeId = ?', whereArgs: [employeeId]);
  }

  static Future<List<Map<String, dynamic>>> fetchTasks(int employeeId) async {
    final db = await database;
    return await db.query(
      'tasks',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
  }

  static Future<int> totalTasks() async {
    final db = await database;
    final tasks = await db.query(
      'tasks',
    );
    return tasks.length;
  }

  static Future<int> completedTasks() async {
    final db = await database;
    final tasks = await db.query('tasks', where: 'isDone = 1');
    return tasks.length;
  }

  static Future<void> addTask(
      int employeeId, String taskDescription, String taskDate) async {
    final db = await database;
    await db.insert('tasks', {
      'employeeId': employeeId,
      'taskDescription': taskDescription,
      'taskDate': taskDate,
      'isDone': 0,
    });
  }

  static Future<void> deleteTask(int taskId) async {
    final db = await database;
    await db.delete('tasks', where: 'taskId = ?', whereArgs: [taskId]);
  }
}

class EmployeeLoginHandler {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initializeDatabase();
    return _database!;
  }

  static Future<Database> _initializeDatabase() async {
    const dbPath =
        r'E:\PROJECT I\Employee Software\oms_x\.dart_tool\sqflite_common_ffi\databases';
    final path = join(dbPath, 'login.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS details (
            username TEXT,
            password TEXT,
            employeeId INTEGER NOT NULL UNIQUE
          )
        ''');
      },
    );
  }

  static Future<Map<String, String>?> fetchLoginDetails(int employeeId) async {
    final db = await database;
    final result = await db.query(
      'details',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );

    if (result.isNotEmpty) {
      return {
        'username': result.first['username'] as String,
        'password': result.first['password'] as String,
      };
    }
    return null;
  }

  static Future<void> upsertLoginDetails(
      int employeeId, String username, String password) async {
    final db = await database;
    final existing = await db.query(
      'details',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );

    if (existing.isNotEmpty) {
      await db.update(
        'details',
        {
          'username': username,
          'password': password,
        },
        where: 'employeeId = ?',
        whereArgs: [employeeId],
      );
    } else {
      await db.insert('details', {
        'username': username,
        'password': password,
        'employeeId': employeeId,
      });
    }
  }
}

class LoginDBHelper {
  static Future<Database> _initializeDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'login.db');
    return openDatabase(path, version: 1, onCreate: (db, version) {
      return db.execute('''
        CREATE TABLE details (
          username TEXT,
          password TEXT,
          clientId INTEGER NOT NULL UNIQUE
        )
      ''');
    });
  }

  static Future<void> addLoginDetails(
      int clientId, String username, String password) async {
    final db = await _initializeDatabase();
    await db.insert('details',
        {'clientId': clientId, 'username': username, 'password': password},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Map<String, dynamic>?> fetchLoginDetails(int clientId) async {
    final db = await _initializeDatabase();
    final result =
        await db.query('details', where: 'clientId = ?', whereArgs: [clientId]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  static Future<void> modifyLoginDetails(
      int clientId, String username, String password) async {
    final db = await _initializeDatabase();
    await db.update('details', {'username': username, 'password': password},
        where: 'clientId = ?', whereArgs: [clientId]);
  }

  static Future<void> deleteLoginDetails(int clientId) async {
    final db = await _initializeDatabase();
    await db.delete('details', where: 'clientId = ?', whereArgs: [clientId]);
  }
}
