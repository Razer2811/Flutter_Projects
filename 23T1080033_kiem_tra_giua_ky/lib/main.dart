import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'db/db_init.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabase(); // chọn SQLite phù hợp với nền tảng đang chạy
  await initializeDateFormatting('vi'); // để hiển thị thứ/ngày tiếng Việt
  runApp(const ExpenseApp());
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý chi tiêu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFFB300)),
        scaffoldBackgroundColor: const Color(0xFFFFFBF0),
      ),
      home: const HomeScreen(),
    );
  }
}
