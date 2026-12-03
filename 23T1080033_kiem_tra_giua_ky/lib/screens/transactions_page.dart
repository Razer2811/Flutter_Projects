import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../utils/format.dart';

/// Danh sách giao dịch, nhóm theo ngày. Vuốt sang trái để xóa.
class TransactionsPage extends StatelessWidget {
  final List<TransactionModel> items;
  final void Function(TransactionModel) onDelete;

  const TransactionsPage({super.key, required this.items, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 72, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text('Chưa có giao dịch nào', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
            const SizedBox(height: 4),
            Text('Nhấn "Thêm giao dịch" để bắt đầu', style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    // Trộn tiêu đề ngày (DateTime) và giao dịch vào 1 danh sách phẳng.
    final rows = <Object>[];
    DateTime? lastDay;
    for (final t in items) {
      final day = DateTime(t.date.year, t.date.month, t.date.day);
      if (day != lastDay) {
        rows.add(day);
        lastDay = day;
      }
      rows.add(t);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];
        if (row is DateTime) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
            child: Text(DateFormat('EEEE, dd/MM', 'vi').format(row),
                style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
          );
        }
        return _TransactionTile(t: row as TransactionModel, onDelete: onDelete);
      },
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel t;
  final void Function(TransactionModel) onDelete;
  const _TransactionTile({required this.t, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final cat = categoryOf(t.category);
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(t),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: Colors.red.shade400, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: cat.color.withOpacity(0.15),
            child: Icon(cat.icon, color: cat.color),
          ),
          title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(t.category),
          trailing: Text(
            '${t.isExpense ? '-' : '+'}${formatMoney(t.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: t.isExpense ? Colors.red.shade600 : Colors.green.shade700,
            ),
          ),
        ),
      ),
    );
  }
}
