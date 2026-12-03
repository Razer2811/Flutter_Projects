import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaction_model.dart';

/// Lớp duy nhất làm việc với SQLite.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'expense.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          is_expense INTEGER NOT NULL,
          category TEXT NOT NULL,
          date TEXT NOT NULL
        )
      '''),
    );
  }

  Future<int> insert(TransactionModel t) async {
    final db = await _database;
    return db.insert('transactions', t.toMap()..remove('id'));
  }

  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Lấy tất cả giao dịch trong 1 tháng, mới nhất trước.
  Future<List<TransactionModel>> getByMonth(DateTime month) async {
    final db = await _database;
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    final rows = await db.query(
      'transactions',
      where: 'date >= ? AND date < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }
}
