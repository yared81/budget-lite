import 'package:intl/intl.dart';

String formatAmount(double amount,
    {bool showSymbol = true, bool forceDecimals = false}) {
  bool hasDecimals = (amount * 100).toInt() % 100 != 0;

  if (!forceDecimals && !hasDecimals) {
    final formatter = NumberFormat.currency(
      symbol: showSymbol ? '\$' : '',
      decimalDigits: 0,
    );
    return formatter.format(amount).replaceAll('USD', '').trim();
  }

  final formatter = NumberFormat.currency(
    symbol: showSymbol ? '\$' : '',
    decimalDigits: 2,
  );
  return formatter.format(amount).replaceAll('USD', '').trim();
}

String formatAmountSimple(double amount) {
  final formatter = NumberFormat.decimalPattern();
  return formatter.format(amount);
}
