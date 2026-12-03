import 'package:material_ui/material_ui.dart';

import 'data/expense.dart';
import 'data/expense_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MocTienApp());
}

const _ink = Color(0xFF1F392F);
const _green = Color(0xFF315B48);
const _lime = Color(0xFFD8F279);
const _paper = Color(0xFFF6F7F1);
const _muted = Color(0xFF89928A);
const _line = Color(0xFFE9ECE5);

class MocTienApp extends StatelessWidget {
  const MocTienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mộc Tiền',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _green,
          surface: _paper,
        ),
        fontFamily: 'Roboto',
      ),
      home: const ExpenseHomePage(),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  int _tabIndex = 0;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  List<Expense> _expenses = [];
  bool _isLoading = true;
  static const _monthlyBudget = 8000000;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    try {
      await ExpenseDatabase.instance.seedIfEmpty();
      final expenses = await ExpenseDatabase.instance.getExpensesForMonth(
        _month,
      );
      if (!mounted) return;
      setState(() {
        _expenses = expenses;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Không thể tải dữ liệu chi tiêu: $error');
    }
  }

  Future<void> _changeMonth(int difference) async {
    setState(() {
      _month = DateTime(_month.year, _month.month + difference);
    });
    await _loadExpenses();
  }

  Future<void> _addExpense() async {
    final expense = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseSheet(),
    );
    if (expense == null) return;

    try {
      await ExpenseDatabase.instance.insertExpense(expense);
      setState(() {
        _month = DateTime(expense.date.year, expense.date.month);
      });
      await _loadExpenses();
      if (mounted) _showMessage('Đã lưu giao dịch vào SQLite');
    } catch (error) {
      if (mounted) _showMessage('Không thể lưu giao dịch: $error');
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    if (expense.id == null) return;
    try {
      await ExpenseDatabase.instance.deleteExpense(expense.id!);
      await _loadExpenses();
      if (mounted) _showMessage('Đã xóa giao dịch');
    } catch (error) {
      if (mounted) _showMessage('Không thể xóa giao dịch: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  int get _totalSpent =>
      _expenses.fold(0, (total, expense) => total + expense.amount);

  @override
  Widget build(BuildContext context) {
    final titles = ['Tổng quan', 'Thống kê', 'Giao dịch', 'Của bạn'];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopBar(title: titles[_tabIndex], onAdd: _addExpense),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _green),
                    )
                  : IndexedStack(
                      index: _tabIndex,
                      children: [
                        _OverviewPage(
                          month: _month,
                          expenses: _expenses,
                          totalSpent: _totalSpent,
                          budget: _monthlyBudget,
                          onMonthChange: _changeMonth,
                          onAdd: _addExpense,
                        ),
                        _StatisticsPage(
                          month: _month,
                          expenses: _expenses,
                          totalSpent: _totalSpent,
                          budget: _monthlyBudget,
                          onMonthChange: _changeMonth,
                        ),
                        _TransactionsPage(
                          month: _month,
                          expenses: _expenses,
                          onMonthChange: _changeMonth,
                          onDelete: _deleteExpense,
                        ),
                        const _ProfilePage(),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tabIndex == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: _addExpense,
              backgroundColor: _lime,
              foregroundColor: _ink,
              elevation: 3,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Thêm giao dịch',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEAF2DD),
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Tổng quan',
          ),
          NavigationDestination(
            icon: Icon(Icons.donut_small_rounded),
            label: 'Thống kê',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_rounded),
            label: 'Giao dịch',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Của bạn',
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title, required this.onAdd});

  final String title;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.spa_rounded, color: _lime, size: 23),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HUSC MONEY',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Thêm giao dịch',
            onPressed: onAdd,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _ink,
            ),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 4),
          CircleAvatar(
            radius: 19,
            backgroundColor: const Color(0xFFE3EBD9),
            child: const Text(
              'A',
              style: TextStyle(
                color: _green,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({
    required this.month,
    required this.expenses,
    required this.totalSpent,
    required this.budget,
    required this.onMonthChange,
    required this.onAdd,
  });

  final DateTime month;
  final List<Expense> expenses;
  final int totalSpent;
  final int budget;
  final ValueChanged<int> onMonthChange;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final progress = (totalSpent / budget).clamp(0.0, 1.0);
    final recent = expenses.take(4).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
      children: [
        Text(
          _greeting(),
          style: const TextStyle(
            color: _muted,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Tiền của bạn,\ntrong tầm tay.',
          style: TextStyle(
            color: _ink,
            fontSize: 31,
            height: 1.12,
            letterSpacing: -1,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 22),
        _MonthPicker(month: month, onMonthChange: onMonthChange),
        const SizedBox(height: 14),
        _BudgetCard(totalSpent: totalSpent, budget: budget, progress: progress),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionTitle(
              title: 'Tuần này',
              subtitle: 'Nhịp chi tiêu 7 ngày gần nhất',
            ),
            IconButton(
              tooltip: 'Thêm giao dịch',
              onPressed: onAdd,
              icon: const Icon(Icons.arrow_forward_rounded, color: _green),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _WeeklyChart(expenses: expenses),
        const SizedBox(height: 24),
        const _SectionTitle(
          title: 'Giao dịch gần đây',
          subtitle: 'Những khoản chi mới nhất của bạn',
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          const _EmptyState(
            title: 'Chưa có khoản chi nào',
            message: 'Thêm giao dịch đầu tiên để bắt đầu theo dõi nhé.',
          )
        else
          ...recent.map((expense) => _ExpenseTile(expense: expense)),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.totalSpent,
    required this.budget,
    required this.progress,
  });

  final int totalSpent;
  final int budget;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 11),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'TỔNG CHI THÁNG NÀY',
                  style: TextStyle(
                    color: Color(0xFFC9D8CE),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.25,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, size: 7, color: _lime),
                    SizedBox(width: 6),
                    Text(
                      'Đang theo dõi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _money(totalSpent),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 33,
              letterSpacing: -1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ngân sách ${_money(budget)}',
            style: const TextStyle(color: Color(0xFFC9D8CE), fontSize: 12),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.17),
              valueColor: const AlwaysStoppedAnimation<Color>(_lime),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${(progress * 100).round()}% ngân sách đã dùng',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                'Còn ${_money((budget - totalSpent).clamp(0, budget))}',
                style: const TextStyle(
                  color: _lime,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day - 6);
    final dailyTotals = List<int>.generate(7, (index) {
      final day = DateTime(start.year, start.month, start.day + index);
      return expenses
          .where(
            (expense) =>
                expense.date.year == day.year &&
                expense.date.month == day.month &&
                expense.date.day == day.day,
          )
          .fold(0, (total, expense) => total + expense.amount);
    });
    final maxAmount = dailyTotals.fold<int>(
      0,
      (max, amount) => amount > max ? amount : max,
    );
    final maxHeight = maxAmount == 0 ? 1 : maxAmount;
    const weekdayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    return Container(
      height: 132,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          final day = DateTime(start.year, start.month, start.day + index);
          final isToday =
              day.year == today.year &&
              day.month == today.month &&
              day.day == today.day;
          final height = dailyTotals[index] == 0
              ? 5.0
              : 52.0 * dailyTotals[index] / maxHeight;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 19,
                  height: height,
                  decoration: BoxDecoration(
                    color: isToday ? _green : const Color(0xFFDDE7DA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  weekdayLabels[day.weekday - 1],
                  style: TextStyle(
                    color: isToday ? _green : _muted,
                    fontSize: 10,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _StatisticsPage extends StatelessWidget {
  const _StatisticsPage({
    required this.month,
    required this.expenses,
    required this.totalSpent,
    required this.budget,
    required this.onMonthChange,
  });

  final DateTime month;
  final List<Expense> expenses;
  final int totalSpent;
  final int budget;
  final ValueChanged<int> onMonthChange;

  @override
  Widget build(BuildContext context) {
    final totals = <String, int>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final categories = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final palette = _categoryPalette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 110),
      children: [
        _MonthPicker(month: month, onMonthChange: onMonthChange),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TỔNG CHI TIÊU',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _money(totalSpent),
                style: const TextStyle(
                  color: _ink,
                  fontSize: 31,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${expenses.length} giao dịch trong tháng',
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              _BudgetProgress(totalSpent: totalSpent, budget: budget),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const _SectionTitle(
          title: 'Chi tiêu theo nhóm',
          subtitle: 'Danh mục được sắp xếp theo số tiền',
        ),
        const SizedBox(height: 14),
        if (categories.isEmpty)
          const _EmptyState(
            title: 'Chưa có dữ liệu',
            message: 'Các khoản chi sẽ xuất hiện ở đây.',
          )
        else
          ...categories.asMap().entries.map((entry) {
            final item = entry.value;
            final color = palette[entry.key % palette.length];
            final percent = totalSpent == 0 ? 0.0 : item.value / totalSpent;
            return _CategoryProgress(
              category: item.key,
              amount: item.value,
              progress: percent,
              color: color,
            );
          }),
        const SizedBox(height: 24),
        const _SectionTitle(
          title: 'Gợi ý nhỏ',
          subtitle: 'Một góc nhìn để chi tiêu chủ động hơn',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF0E3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: _green),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ghi lại khoản chi ngay khi phát sinh để bức tranh tháng luôn chính xác.',
                  style: TextStyle(
                    color: _ink,
                    height: 1.45,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryProgress extends StatelessWidget {
  const _CategoryProgress({
    required this.category,
    required this.amount,
    required this.progress,
    required this.color,
  });

  final String category;
  final int amount;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          _CategoryIcon(category: category, size: 43),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      _money(amount),
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE9ECE5),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionsPage extends StatelessWidget {
  const _TransactionsPage({
    required this.month,
    required this.expenses,
    required this.onMonthChange,
    required this.onDelete,
  });

  final DateTime month;
  final List<Expense> expenses;
  final ValueChanged<int> onMonthChange;
  final ValueChanged<Expense> onDelete;

  @override
  Widget build(BuildContext context) {
    final byDate = <String, List<Expense>>{};
    for (final expense in expenses) {
      final key = _dateGroup(expense.date);
      byDate.putIfAbsent(key, () => []).add(expense);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 110),
      children: [
        _MonthPicker(month: month, onMonthChange: onMonthChange),
        const SizedBox(height: 19),
        if (expenses.isEmpty)
          const _EmptyState(
            title: 'Tháng này chưa có giao dịch',
            message: 'Nhấn nút bên dưới để thêm khoản chi đầu tiên.',
          )
        else
          for (final group in byDate.entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 9, top: 8),
              child: Text(
                group.key,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final expense in group.value)
              Dismissible(
                key: ValueKey(expense.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8E3DE),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFB44F40),
                  ),
                ),
                onDismissed: (_) => onDelete(expense),
                child: _ExpenseTile(expense: expense),
              ),
          ],
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          _CategoryIcon(category: expense.category, size: 43),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.category}  ·  ${_time(expense.date)}',
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '-${_money(expense.amount)}',
            style: const TextStyle(
              color: _ink,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: Color(0xFFD8F279),
                child: Text(
                  'A',
                  style: TextStyle(
                    color: _green,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tài chính của bạn',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Thói quen nhỏ, thay đổi lớn',
                    style: TextStyle(color: Color(0xFFC9D8CE), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(
          title: 'Cài đặt',
          subtitle: 'Mọi thứ cần thiết, gọn trong một chỗ',
        ),
        const SizedBox(height: 12),
        const _SettingsTile(
          icon: Icons.savings_outlined,
          title: 'Ngân sách tháng',
          subtitle: 'Theo dõi giới hạn chi tiêu',
        ),
        const _SettingsTile(
          icon: Icons.lock_outline_rounded,
          title: 'Dữ liệu riêng tư',
          subtitle: 'Giao dịch được lưu trên thiết bị',
        ),
        const _SettingsTile(
          icon: Icons.storage_outlined,
          title: 'Lưu trữ SQLite',
          subtitle: 'Dữ liệu vẫn còn khi mở lại ứng dụng',
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            'MỘC TIỀN  ·  CHI TIÊU CÓ Ý THỨC',
            style: TextStyle(
              color: _muted,
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF0E3),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: _green, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: _muted, fontSize: 11),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: _muted,
        size: 21,
      ),
    );
  }
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({required this.month, required this.onMonthChange});

  final DateTime month;
  final ValueChanged<int> onMonthChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Tháng trước',
          visualDensity: VisualDensity.compact,
          onPressed: () => onMonthChange(-1),
          icon: const Icon(Icons.chevron_left_rounded, color: _ink),
        ),
        Text(
          _monthName(month),
          style: const TextStyle(
            color: _ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        IconButton(
          tooltip: 'Tháng sau',
          visualDensity: VisualDensity.compact,
          onPressed: () => onMonthChange(1),
          icon: const Icon(Icons.chevron_right_rounded, color: _ink),
        ),
        const Spacer(),
        const Icon(Icons.calendar_month_outlined, size: 16, color: _green),
        const SizedBox(width: 6),
        const Text(
          'Theo tháng',
          style: TextStyle(
            color: _green,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
      ],
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category, this.size = 46});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      'Ăn uống' => Icons.restaurant_rounded,
      'Cà phê' => Icons.coffee_rounded,
      'Di chuyển' => Icons.directions_car_rounded,
      'Mua sắm' => Icons.shopping_bag_rounded,
      'Sức khỏe' => Icons.favorite_rounded,
      _ => Icons.receipt_long_rounded,
    };
    final color = switch (category) {
      'Ăn uống' => const Color(0xFFB96D49),
      'Cà phê' => const Color(0xFF926B4D),
      'Di chuyển' => const Color(0xFF4D8A85),
      'Mua sắm' => const Color(0xFF788B4F),
      'Sức khỏe' => const Color(0xFFC76F67),
      _ => _green,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: color, size: size * 0.46),
    );
  }
}

class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({required this.totalSpent, required this.budget});

  final int totalSpent;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final ratio = budget == 0 ? 0.0 : (totalSpent / budget).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Tiến độ ngân sách',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
            ),
            Text(
              '${(ratio * 100).round()}%',
              style: const TextStyle(
                color: _green,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: _line,
            valueColor: const AlwaysStoppedAnimation<Color>(_green),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          const Icon(Icons.spa_outlined, color: _green, size: 27),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = 'Ăn uống';
  DateTime _date = DateTime.now();

  static const _categories = [
    'Ăn uống',
    'Cà phê',
    'Di chuyển',
    'Mua sắm',
    'Sức khỏe',
    'Khác',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.parse(_amountController.text.replaceAll('.', ''));
    Navigator.of(context).pop(
      Expense(
        title: _titleController.text.trim(),
        category: _category,
        amount: amount,
        date: _date,
      ),
    );
  }

  Future<void> _chooseDate() async {
    final today = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
      helpText: 'Chọn ngày giao dịch',
    );
    if (selectedDate != null) {
      setState(() => _date = selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(22, 12, 22, bottomInset + 22),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _line,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(height: 21),
                const Text(
                  'Ghi lại khoản chi',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Một phút hôm nay, rõ ràng cả tháng.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 20),
                const _FieldLabel('Tên giao dịch'),
                TextFormField(
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration('Ví dụ: Bữa trưa'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nhập tên giao dịch'
                      : null,
                ),
                const SizedBox(height: 15),
                const _FieldLabel('Số tiền'),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('0 đ').copyWith(
                    suffixText: 'VND',
                    suffixStyle: const TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(
                      (value ?? '').replaceAll('.', ''),
                    );
                    if (amount == null || amount <= 0) {
                      return 'Nhập số tiền lớn hơn 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                const _FieldLabel('Ngày giao dịch'),
                OutlinedButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 17),
                  label: Text(
                    '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _green,
                    minimumSize: const Size(double.infinity, 46),
                    alignment: Alignment.centerLeft,
                    side: const BorderSide(color: _line),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const _FieldLabel('Danh mục'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((category) {
                    final selected = category == _category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => setState(() => _category = category),
                      selectedColor: const Color(0xFFE7F0DA),
                      backgroundColor: _paper,
                      side: BorderSide(color: selected ? _green : _line),
                      labelStyle: TextStyle(
                        color: selected ? _green : _muted,
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      showCheckmark: false,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 23),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Lưu giao dịch',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          color: _ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFFAAB0A9), fontSize: 13),
    filled: true,
    fillColor: _paper,
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _green, width: 1.3),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFC76F67)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFC76F67), width: 1.3),
    ),
  );
}

const _categoryPalette = [
  Color(0xFF4D8A85),
  Color(0xFFB96D49),
  Color(0xFF788B4F),
  Color(0xFF926B4D),
  Color(0xFFC76F67),
];

String _money(int amount) {
  final digits = amount.toString();
  final result = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) result.write('.');
    result.write(digits[index]);
  }
  return '${result.toString()} đ';
}

String _monthName(DateTime month) {
  const names = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];
  return '${names[month.month - 1]} ${month.year}';
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 11) return 'Chào buổi sáng 👋';
  if (hour < 18) return 'Chào buổi chiều 👋';
  return 'Chào buổi tối 👋';
}

String _time(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

String _dateGroup(DateTime date) {
  final today = DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final todayDate = DateTime(today.year, today.month, today.day);
  if (day == todayDate) return 'Hôm nay';
  if (day == todayDate.subtract(const Duration(days: 1))) return 'Hôm qua';
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
