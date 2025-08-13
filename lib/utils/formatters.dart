import 'package:intl/intl.dart';

// Formats a double value into a currency string with the Nigerian Naira symbol.
String formatCurrency(double amount) {
  // --- CORRECTION: Using a pattern that omits the default sign ---
  return NumberFormat.currency(locale: 'en_NG', symbol: '₦', decimalDigits: 2, customPattern: '₦ #,##0.00').format(amount);
}

// Formats a DateTime object into a readable string like "August 12, 2025".
String formatDate(DateTime date) {
  return DateFormat.yMMMMd('en_US').format(date);
}
