import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static const _version = 3;
  static const _dbName = 'budget_lite.db';
  static Database? _db;

  static Future<Database> get instance async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onUpgrade(
      Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE titles (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          default_category_id INTEGER,
          FOREIGN KEY (default_category_id) REFERENCES categories(id)
        )''');
    }
    if (oldVersion < 3) {
      // Add name to transactions
      await db.execute('ALTER TABLE transactions ADD COLUMN name TEXT');
      // Add color to accounts
      await db.execute('ALTER TABLE accounts ADD COLUMN color TEXT');
      // Add color to budgets
      await db.execute('ALTER TABLE budgets ADD COLUMN color TEXT');
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Accounts Table
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        color TEXT
      )''');

    // Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color TEXT,
        icon TEXT
      )''');

    // Titles (Payees) Table
    await db.execute('''
      CREATE TABLE titles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        default_category_id INTEGER,
        FOREIGN KEY (default_category_id) REFERENCES categories(id)
      )''');

    // Transactions Table
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        account_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        note TEXT,
        FOREIGN KEY (account_id) REFERENCES accounts(id),
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )''');

    // Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        category_id INTEGER,
        color TEXT,
        start_date TEXT,
        end_date TEXT,
        FOREIGN KEY (category_id) REFERENCES categories(id)
      )''');

    // Subscriptions Table
    await db.execute('''
      CREATE TABLE subscriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        interval TEXT NOT NULL
      )''');

    // Initial Data
    await db.insert('accounts', {'name': 'Main Wallet', 'balance': 1000.0});

    final List<Map<String, dynamic>> defaultCategories = [
      {'name': 'Dining', 'color': '0xFF607D8B', 'icon': 'cutlery.png'},
      {'name': 'Groceries', 'color': '0xFF4CAF50', 'icon': 'groceries.png'},
      {'name': 'Shopping', 'color': '0xFFE91E63', 'icon': 'shopping.png'},
      {'name': 'Transit', 'color': '0xFFFFEB3B', 'icon': 'tram.png'},
      {'name': 'Entertainment', 'color': '0xFF2196F3', 'icon': 'popcorn.png'},
      {'name': 'Bills & Fees', 'color': '0xFF4CAF50', 'icon': 'bills.png'},
      {'name': 'Gifts', 'color': '0xFFF44336', 'icon': 'gift.png'},
      {'name': 'Beauty', 'color': '0xFF9C27B0', 'icon': 'flower.png'},
      {'name': 'Work', 'color': '0xFF795548', 'icon': 'briefcase.png'},
      {'name': 'Travel', 'color': '0xFFFF9800', 'icon': 'plane.png'},
      {'name': 'Income', 'color': '0xFF9575CD', 'icon': 'coin.png'},
      {'name': 'Others', 'color': '0xFF78909C', 'icon': 'idea.png'},
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }
}
