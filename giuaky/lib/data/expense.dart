class Expense {
  const Expense({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
  });

  final int? id;
  final String title;
  final String category;
  final int amount;
  final DateTime date;

  Map<String, Object?> toMap() {
    return {
      'title': title,
      'category': category,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Expense.fromMap(Map<String, Object?> map) {
    return Expense(
      id: map['id'] as int,
      title: map['title'] as String,
      category: map['category'] as String,
      amount: map['amount'] as int,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    );
  }
}
