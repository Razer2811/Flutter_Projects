import 'package:flutter_test/flutter_test.dart';
import 'package:giuaky/data/expense.dart';

void main() {
  test('expense maps preserve fields for SQLite storage', () {
    final date = DateTime(2026, 12, 3, 10, 30);
    final expense = Expense(
      id: 7,
      title: 'Bữa trưa',
      category: 'Ăn uống',
      amount: 85000,
      date: DateTime(2026, 12, 3, 10, 30),
    );

    final stored = {...expense.toMap(), 'id': expense.id};
    final restored = Expense.fromMap(stored);

    expect(restored.id, 7);
    expect(restored.title, 'Bữa trưa');
    expect(restored.category, 'Ăn uống');
    expect(restored.amount, 85000);
    expect(restored.date, date);
  });
}
