import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'database_initializer_stub.dart'
    if (dart.library.io) 'database_initializer_io.dart'
    as initializer;
import 'expense.dart';

class ExpenseDatabase {
  ExpenseDatabase._();

  static final ExpenseDatabase instance = ExpenseDatabase._();

  Database? _database;
  Future<void>? _factoryInitialization;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final initialization = _factoryInitialization ??= initializer
        .initializeDatabaseFactory();
    await initialization;
    final databasesPath = await getDatabasesPath();
    _database = await openDatabase(
      path.join(databasesPath, 'moc_tien.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            amount INTEGER NOT NULL CHECK (amount > 0),
            date INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  Future<void> seedIfEmpty() async {
    final db = await database;
    final seedMarker = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['sample_data_seeded'],
      limit: 1,
    );
    if (seedMarker.isNotEmpty) return;

    final now = DateTime.now();
    final examples = <Expense>[
      Expense(
        title: 'Bữa trưa văn phòng',
        category: 'Ăn uống',
        amount: 85000,
        date: DateTime(now.year, now.month, now.day),
      ),
      Expense(
        title: 'Cà phê cuối tuần',
        category: 'Cà phê',
        amount: 55000,
        date: DateTime(now.year, now.month, now.day - 1),
      ),
      Expense(
        title: 'Đi lại',
        category: 'Di chuyển',
        amount: 120000,
        date: DateTime(now.year, now.month, now.day - 2),
      ),
      Expense(
        title: 'Mua thực phẩm',
        category: 'Mua sắm',
        amount: 365000,
        date: DateTime(now.year, now.month, now.day - 3),
      ),
      Expense(
        title: 'Bữa tối cùng bạn',
        category: 'Ăn uống',
        amount: 210000,
        date: DateTime(now.year, now.month, now.day - 4),
      ),
      Expense(
        title: 'Gói nghe nhạc',
        category: 'Khác',
        amount: 79000,
        date: DateTime(now.year, now.month, now.day - 5),
      ),
    ];

    await db.transaction((transaction) async {
      for (final expense in examples) {
        await transaction.insert('expenses', expense.toMap());
      }
      await transaction.insert('settings', {
        'key': 'sample_data_seeded',
        'value': 'true',
      });
    });
  }

  Future<List<Expense>> getExpensesForMonth(DateTime month) async {
    final db = await database;
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final rows = await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return db.insert('expenses', expense.toMap());
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
