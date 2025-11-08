import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._();
  static Database? _database;

  DBHelper._();

  factory DBHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'records.db');
    // print('Database Path: $path');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE IF NOT EXISTS input_data(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            income TEXT,
            expenditure TEXT,
            tax TEXT,
            vat TEXT,
            tds TEXT,
            paymentDetails TEXT,
            remarks TEXT,
            timeStamp Text NOT NULL UNIQUE,
            clientId INTEGER,
          )
        ''');
      },
    );
  }

  Future<void> insertData(Map<String, dynamic> data) async {
    final db = await database;
    var existingRecord = await db.query(
      'input_data',
      where: 'timeStamp = ? AND clientId = ?',
      whereArgs: [data['timeStamp'], data['clientId']],
    );

    if (existingRecord.isNotEmpty) {
      await db.update(
        'input_data',
        data,
        where: 'timeStamp = ? AND clientId = ?',
        whereArgs: [data['timeStamp'], data['clientId']],
      );
    } else {
      await db.insert('input_data', data);
    }
  }

  Future<List<Map<String, dynamic>>> getPastRecords(int clientId) async {
    final db = await database;
    var result = await db.query(
      'input_data',
      where: 'clientId = ?',
      whereArgs: [clientId],
    );
    return result;
  }
}

class BalanceSheetDbHelper {
  static final BalanceSheetDbHelper _instance =
      BalanceSheetDbHelper._internal();

  factory BalanceSheetDbHelper() => _instance;

  BalanceSheetDbHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'company_balance_sheet.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS balance_sheet (
            client_id INTEGER PRIMARY KEY,
            property_plant_equipment REAL,
            intangible_assets REAL,
            biological_assets REAL,
            investment_property REAL,
            investments_in_associates REAL,
            other_investments REAL,
            deferred_tax_assets REAL,
            other_receivables REAL,
            fixed_assets REAL,
            current_assets REAL,
            debtors REAL,
            other_assets REAL,
            loans_and_borrowings_non_current REAL,
            employee_benefits_non_current REAL,
            deferred_government_grants REAL,
            derivative_financial_liabilities REAL,
            provisions_non_current REAL,
            deferred_tax_liabilities REAL,
            loans_and_borrowings_current REAL,
            creditors REAL,
            debentures REAL,
            reserves REAL,
            profit_margin REAL,
            operating_costs REAL,
            non_operating_costs REAL,
            revenue_growth REAL,
            borrowings REAL,
            customer_retention REAL,
            budget REAL
          )
        ''');
      },
    );
  }

  Map<String, String> reverseMap = {
    'Property, Plant & Equipment': 'property_plant_equipment',
    'Intangible Assets': 'intangible_assets',
    'Biological Assets': 'biological_assets',
    'Investment Property': 'investment_property',
    'Investments in Associates': 'investments_in_associates',
    'Other Investments': 'other_investments',
    'Deferred Tax Assets': 'deferred_tax_assets',
    'Other Receivables': 'other_receivables',
    'Fixed Assets': 'fixed_assets',
    'Current Assets': 'current_assets',
    'Debtors': 'debtors',
    'Other Assets': 'other_assets',
    'Loans and Borrowings (Non-Current)': 'loans_and_borrowings_non_current',
    'Employee Benefits (Non-Current)': 'employee_benefits_non_current',
    'Deferred Government Grants': 'deferred_government_grants',
    'Derivative Financial Liabilities': 'derivative_financial_liabilities',
    'Provisions (Non-Current)': 'provisions_non_current',
    'Deferred Tax Liabilities': 'deferred_tax_liabilities',
    'Loans and Borrowings (Current)': 'loans_and_borrowings_current',
    'Creditors': 'creditors',
    'Debentures': 'debentures',
    'Reserves': 'reserves',
    'Profit Margin': 'profit_margin',
    'Operating Costs': 'operating_costs',
    'Non Operating Costs': 'non_operating_costs',
    'Revenue Growth': 'revenue_growth',
    'Borrowings': 'borrowings',
    'Customer Retention': 'customer_retention',
    'Budget': 'budget',
  };

  String getColumnName(String category) {
    return reverseMap[category] ?? '';
  }

  Future<bool> doesClientExist(int clientId) async {
    final db = await database;
    var result = await db.query(
      'balance_sheet',
      where: 'client_id = ?',
      whereArgs: [clientId],
    );
    return result.isNotEmpty;
  }

  Future<void> insertNewClient(int clientId) async {
    final db = await database;

    Map<String, dynamic> initialData = {
      'client_id': clientId,
    };
    for (var column in reverseMap.values) {
      initialData[column] = 0.0;
    }

    await db.insert('balance_sheet', initialData);
  }

  // Future<Map<String, Map<String, double>>> getBalanceSheet(int clientId) async {
  //   final db = await database;
  //   var result = await db.query('balance_sheet', where: 'client_id = ?', whereArgs: [clientId]);

  //   if (result.isNotEmpty) {
  //     var row = result.first;

  //     Map<String, double> assets = {};
  //     Map<String, double> liabilities = {};

  //     reverseMap.forEach((key, value) {
  //       double amount = row[value] as double;

  //       if (key == 'Property, Plant & Equipment' ||
  //           key == 'Intangible Assets' ||
  //           key == 'Biological Assets' ||
  //           key == 'Investment Property' ||
  //           key == 'Investments in Associates' ||
  //           key == 'Other Investments' ||
  //           key == 'Deferred Tax Assets' ||
  //           key == 'Other Receivables' ||
  //           key == 'Fixed Assets' ||
  //           key == 'Current Assets' ||
  //           key == 'Debtors' ||
  //           key == 'Other Assets') {
  //         assets[key] = amount;
  //       } else {
  //         liabilities[key] = amount;
  //       }
  //     });

  //     return {
  //       'assets': assets,
  //       'liabilities': liabilities,
  //     };
  //   }
  //   return {'assets': {}, 'liabilities': {}};
  // }

  Future<Map<String, double>> getAssets(int clientId) async {
    final db = await database;
    var result = await db
        .query('balance_sheet', where: 'client_id = ?', whereArgs: [clientId]);

    if (result.isNotEmpty) {
      var row = result.first;
      return {
        'Property, Plant & Equipment':
            row['property_plant_equipment'] as double,
        'Intangible Assets': row['intangible_assets'] as double,
        'Biological Assets': row['biological_assets'] as double,
        'Investment Property': row['investment_property'] as double,
        'Investments in Associates': row['investments_in_associates'] as double,
        'Other Investments': row['other_investments'] as double,
        'Deferred Tax Assets': row['deferred_tax_assets'] as double,
        'Other Receivables': row['other_receivables'] as double,
        'Fixed Assets': row['fixed_assets'] as double,
        'Current Assets': row['current_assets'] as double,
        'Debtors': row['debtors'] as double,
        'Other Assets': row['other_assets'] as double,
      };
    }
    return {};
  }

  Future<Map<String, double>> getLiabilities(int clientId) async {
    final db = await database;
    var result = await db
        .query('balance_sheet', where: 'client_id = ?', whereArgs: [clientId]);

    if (result.isNotEmpty) {
      var row = result.first;
      return {
        'Loans and Borrowings (Non-Current)':
            row['loans_and_borrowings_non_current'] as double,
        'Employee Benefits (Non-Current)':
            row['employee_benefits_non_current'] as double,
        'Deferred Government Grants':
            row['deferred_government_grants'] as double,
        'Derivative Financial Liabilities':
            row['derivative_financial_liabilities'] as double,
        'Provisions (Non-Current)': row['provisions_non_current'] as double,
        'Deferred Tax Liabilities': row['deferred_tax_liabilities'] as double,
        'Loans and Borrowings (Current)':
            row['loans_and_borrowings_current'] as double,
        'Creditors': row['creditors'] as double,
        'Debentures': row['debentures'] as double,
        'Reserves': row['reserves'] as double,
      };
    }
    return {};
  }

  Future<Map<String, double>> getFinancialInsights(int clientId) async {
    final db = await database;
    var result = await db
        .query('balance_sheet', where: 'client_id = ?', whereArgs: [clientId]);

    if (result.isNotEmpty) {
      var row = result.first;
      return {
        'Profit Margin': row['profit_margin'] as double,
        'Operating Costs': row['operating_costs'] as double,
        'Non Operating Costs': row['non_operating_costs'] as double,
        'Revenue Growth': row['revenue_growth'] as double,
        'Borrowings': row['borrowings'] as double,
        'Customer Retention': row['customer_retention'] as double,
        'Budget': row['budget'] as double,
      };
    }
    return {};
  }

  Future<void> updateBalanceSheet(
      int clientId, Map<String, double> updates) async {
    final db = await database;

    Map<String, dynamic> updatedData = {};
    updates.forEach((key, value) {
      String columnName = getColumnName(key);
      if (columnName.isNotEmpty) {
        updatedData[columnName] = value;
      }
    });

    await db.update(
      'balance_sheet',
      updatedData,
      where: 'client_id = ?',
      whereArgs: [clientId],
    );
  }
}

class ClientDBHelper {
  static final ClientDBHelper _instance = ClientDBHelper._internal();
  static Database? _database;

  factory ClientDBHelper() {
    return _instance;
  }

  ClientDBHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await databaseFactory.getDatabasesPath();
    final path = join(dbPath, 'clients.db');

    return await databaseFactory.openDatabase(path,
        options: OpenDatabaseOptions(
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
            await db.execute('''
          CREATE TABLE IF NOT EXISTS employee_client (
            employeeId INTEGER NOT NULL,
            clientId INTEGER NOT NULL,
            UNIQUE(employeeId, clientId),
            FOREIGN KEY (clientId) REFERENCES clients(clientId)
          );
        ''');
          },
        ));
  }

  Future<List<Map<String, dynamic>>> getClients(int employeeId) async {
    final db = await database;
    final z = await db.rawQuery('''
    SELECT c.* FROM clients c
    INNER JOIN employee_client ec ON c.clientId = ec.clientId
    WHERE ec.employeeId = ?
  ''', [employeeId]);
    print(z);
    return z;
  }

  Future<int> getTotalClients(int employeeId) async {
    final db = await database;
    final result = await db.rawQuery('''
    SELECT COUNT(DISTINCT clientId) AS totalClients
    FROM employee_client
    WHERE employeeId = ?
  ''', [employeeId]);
    return Sqflite.firstIntValue(result) ?? 0;
  }
}

class EmployeeDBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'employees.db');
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

  static Future<int> addEmployee(
      String name, String position, double salary) async {
    final db = await database;
    return await db.insert('employees', {
      'name': name,
      'position': position,
      'salary': salary,
    });
  }

  static Future<Map<String, dynamic>?> getEmployeeInfo(int employeeId) async {
    final db = await database;
    final result = await db.query(
      'employees',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<int> deleteEmployee(int employeeId) async {
    final db = await database;
    return await db.delete(
      'employees',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
  }

  static Future<int> addTask(
      int employeeId, String taskDescription, String taskDate) async {
    final db = await database;
    return await db.insert('tasks', {
      'employeeId': employeeId,
      'taskDescription': taskDescription,
      'taskDate': taskDate,
      'isDone': 0,
    });
  }

  static Future<List<Map<String, dynamic>>> getTasksByEmployee(
      int employeeId) async {
    final db = await database;
    return await db.query(
      'tasks',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
    );
  }

  static Future<int> deleteTask(int taskId) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'taskId = ?',
      whereArgs: [taskId],
    );
  }

  static Future<int> updateTaskStatus(int taskId, bool isDone) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'isDone': isDone ? 1 : 0},
      where: 'taskId = ?',
      whereArgs: [taskId],
    );
  }
}
