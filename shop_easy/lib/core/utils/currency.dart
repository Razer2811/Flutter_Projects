// DummyJSON returns USD; production currency conversion needs a live rate.
const double demoUsdToVndRate = 25000;

int convertUsdToVndForDemo(double amountInUsd) {
  return (amountInUsd * demoUsdToVndRate).round();
}

String formatVnd(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return '$formatted đ';
}
