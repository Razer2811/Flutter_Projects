import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../utils/format.dart';

/// Thống kê chi tiêu theo danh mục trong tháng.
class StatsPage extends StatelessWidget {
  final List<TransactionModel> items;
  const StatsPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final totals = <String, double>{};
    for (final t in items.where((t) => t.isExpense)) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final total = totals.values.fold(0.0, (a, b) => a + b);
    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    if (sorted.isEmpty) {
      return Center(
        child: Text('Chưa có khoản chi nào trong tháng này', style: TextStyle(color: Colors.grey.shade600)),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        const Text('Chi tiêu theo danh mục', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (final e in sorted) _CategoryRow(name: e.key, amount: e.value, percent: e.value / total),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String name;
  final double amount, percent;
  const _CategoryRow({required this.name, required this.amount, required this.percent});

  @override
  Widget build(BuildContext context) {
    final cat = categoryOf(name);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: cat.color.withOpacity(0.15),
                  child: Icon(cat.icon, size: 18, color: cat.color),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600))),
                Text(formatMoney(amount), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 8,
                      color: cat.color,
                      backgroundColor: cat.color.withOpacity(0.12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('${(percent * 100).toStringAsFixed(0)}%', style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
