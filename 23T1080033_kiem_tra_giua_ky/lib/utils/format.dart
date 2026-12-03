import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'vi_VN', symbol: '₫', decimalDigits: 0);

/// 1500000 -> "1.500.000 ₫"
String formatMoney(double value) => _money.format(value);
