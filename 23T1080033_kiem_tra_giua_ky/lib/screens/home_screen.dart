import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaction_model.dart';
import '../utils/format.dart';
import 'add_transaction_screen.dart';
import 'stats_page.dart';
import 'transactions_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  List<TransactionModel> _items = [];
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await DatabaseHelper.instance.getByMonth(_month);
      if (mounted) setState(() => _items = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Lỗi đọc dữ liệu: $e'),
            duration: const Duration(seconds: 10)),
      );
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _load();
  }

  Future<void> _openAdd() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (added == true) _load();
  }

  Future<void> _delete(TransactionModel t) async {
    await DatabaseHelper.instance.delete(t.id!);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${t.title}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () async {
            await DatabaseHelper.instance.insert(t);
            _load();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final income =
        _items.where((t) => !t.isExpense).fold(0.0, (s, t) => s + t.amount);
    final expense =
        _items.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      body: Column(
        children: [
          _Header(
            month: _month,
            income: income,
            expense: expense,
            onPrev: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          Expanded(
            child: _tab == 0
                ? TransactionsPage(items: _items, onDelete: _delete)
                : StatsPage(items: _items),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text('Thêm giao dịch'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Giao dịch'),
          NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Thống kê'),
        ],
      ),
    );
  }
}

/// Phần đầu trang: chọn tháng + số dư + thu/chi.
/// Phần đầu trang: chọn tháng + số dư + thu/chi.
class _Header extends StatelessWidget {
  final DateTime month;
  final double income, expense;
  final VoidCallback onPrev, onNext;

  const _Header({
    required this.month,
    required this.income,
    required this.expense,
    required this.onPrev,
    required this.onNext,
  });

  static const _ink = Color(0xFF3E2723);      // chữ nâu đậm
  static const _inkSoft = Color(0xFF6D4C41);  // chữ nâu nhạt

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFB300), Color(0xFFFFD54F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(onPressed: onPrev, icon: const Icon(Icons.chevron_left, color: _ink)),
              Text('Tháng ${month.month}/${month.year}',
                  style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w600)),
              IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right, color: _ink)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Số dư trong tháng', style: TextStyle(color: _inkSoft)),
          const SizedBox(height: 4),
          Text(formatMoney(income - expense),
              style: const TextStyle(color: _ink, fontSize: 34, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _Pill(icon: Icons.arrow_downward, label: 'Thu nhập', value: income)),
              const SizedBox(width: 12),
              Expanded(child: _Pill(icon: Icons.arrow_upward, label: 'Chi tiêu', value: expense)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;
  const _Pill({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white,
            child: Icon(icon, size: 16, color: const Color(0xFF3E2723)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 0),
                Text(label, style: const TextStyle(color: Color(0xFF6D4C41), fontSize: 12)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatMoney(value),
                      style: const TextStyle(color: Color(0xFF3E2723), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
