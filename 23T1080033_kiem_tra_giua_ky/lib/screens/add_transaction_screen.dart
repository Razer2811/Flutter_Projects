import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import '../models/transaction_model.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isExpense = true;
  late String _category = expenseCategories.first.name;
  DateTime _date = DateTime.now();

  List<Category> get _categories =>
      _isExpense ? expenseCategories : incomeCategories;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final note = _noteCtrl.text.trim();
    try {
      await DatabaseHelper.instance.insert(
        TransactionModel(
          title: note.isEmpty ? _category : note,
          amount: double.parse(_amountCtrl.text),
          isExpense: _isExpense,
          category: _category,
          date: _date,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      // Hiện lỗi ra màn hình thay vì im lặng
      if (!mounted) return;
      setState(() => _saving = false);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Không lưu được'),
          content: SingleChildScrollView(child: SelectableText('$e')),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng')),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _isExpense ? Colors.red.shade600 : Colors.green.shade700;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Thêm giao dịch'),
          backgroundColor: Colors.transparent),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                    value: true,
                    label: Text('Chi tiêu'),
                    icon: Icon(Icons.arrow_upward)),
                ButtonSegment(
                    value: false,
                    label: Text('Thu nhập'),
                    icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_isExpense},
              onSelectionChanged: (s) => setState(() {
                _isExpense = s.first;
                _category = _categories.first.name; // đổi loại -> đổi danh mục
              }),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold, color: color),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0',
                suffixText: '₫',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return (n == null || n <= 0) ? 'Vui lòng nhập số tiền' : null;
              },
            ),
            const SizedBox(height: 24),
            const Text('Danh mục',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _categories)
                  ChoiceChip(
                    avatar: Icon(c.icon, size: 18, color: c.color),
                    label: Text(c.name),
                    selected: _category == c.name,
                    onSelected: (_) => setState(() => _category = c.name),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: 'Ghi chú (không bắt buộc)',
                prefixIcon: const Icon(Icons.edit_note),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Ngày',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(DateFormat('dd/MM/yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check),
              label: const Text('Lưu'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
