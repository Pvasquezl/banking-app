import 'package:intl/intl.dart';

/// Importe con la moneda de la cuenta y el formato numérico del [locale].
String formatMoney(double amount, String currency, String locale) {
  final number = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 2,
  );
  return '$currency ${number.format(amount)}';
}
