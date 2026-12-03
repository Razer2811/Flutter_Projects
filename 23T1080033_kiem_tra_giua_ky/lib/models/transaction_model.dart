import 'package:flutter/material.dart';

/// Danh mục chi tiêu / thu nhập (cố định, đủ dùng và dễ hiểu).
class Category {
  final String name;
  final IconData icon;
  final Color color;
  const Category(this.name, this.icon, this.color);
}

const expenseCategories = [
  Category('Ăn uống', Icons.restaurant, Color(0xFFFF7043)),
  Category('Di chuyển', Icons.directions_bus, Color(0xFF42A5F5)),
  Category('Mua sắm', Icons.shopping_bag, Color(0xFFAB47BC)),
  Category('Hóa đơn', Icons.receipt_long, Color(0xFFFFCA28)),
  Category('Giải trí', Icons.movie, Color(0xFFEC407A)),
  Category('Sức khỏe', Icons.favorite, Color(0xFFEF5350)),
  Category('Học tập', Icons.school, Color(0xFF5C6BC0)),
  Category('Khác', Icons.more_horiz, Color(0xFF78909C)),
];

const incomeCategories = [
  Category('Lương', Icons.account_balance_wallet, Color(0xFF26A69A)),
  Category('Thưởng', Icons.card_giftcard, Color(0xFF66BB6A)),
  Category('Thu nhập khác', Icons.savings, Color(0xFF9CCC65)),
];

Category categoryOf(String name) => [...expenseCategories, ...incomeCategories]
    .firstWhere((c) => c.name == name, orElse: () => expenseCategories.last);

class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final bool isExpense;
  final String category;
  final DateTime date;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.isExpense,
    required this.category,
    required this.date,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'is_expense': isExpense ? 1 : 0,
        'category': category,
        'date': date.toIso8601String(),
      };

  factory TransactionModel.fromMap(Map<String, Object?> m) => TransactionModel(
        id: m['id'] as int,
        title: m['title'] as String,
        amount: (m['amount'] as num).toDouble(),
        isExpense: m['is_expense'] == 1,
        category: m['category'] as String,
        date: DateTime.parse(m['date'] as String),
      );
}
