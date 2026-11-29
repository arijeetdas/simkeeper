import 'package:intl/intl.dart';

/// Amounts are stored as integer minor units (paise, cents) to avoid
/// floating-point rounding in totals.
class Money {
  const Money(this.minor, this.currency);

  final int minor;
  final String currency;

  double get major => minor / 100;

  static int? parseMinor(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value < 0) return null;
    return (value * 100).round();
  }

  String format({bool compact = false}) =>
      formatMinor(minor, currency, compact: compact);

  static String formatMinor(
    int minor,
    String currency, {
    bool compact = false,
  }) {
    final symbol = currencySymbol(currency);
    final value = minor / 100;
    final decimals = minor % 100 == 0 ? 0 : 2;
    if (compact && value >= 100000) {
      return '$symbol${NumberFormat.compact().format(value)}';
    }
    final pattern = currency == 'INR'
        ? NumberFormat.currency(
            locale: 'en_IN',
            symbol: symbol,
            decimalDigits: decimals,
          )
        : NumberFormat.currency(symbol: symbol, decimalDigits: decimals);
    return pattern.format(value);
  }

  static String currencySymbol(String code) => switch (code) {
    'INR' => '₹',
    'USD' || 'CAD' || 'AUD' || 'SGD' || 'MXN' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    'JPY' => '¥',
    'AED' => 'AED ',
    'SAR' => 'SAR ',
    'BDT' => '৳',
    'PKR' => 'Rs ',
    'LKR' => 'Rs ',
    'NPR' => 'Rs ',
    'NGN' => '₦',
    'KES' => 'KSh ',
    'ZAR' => 'R',
    'BRL' => r'R$',
    'IDR' => 'Rp ',
    'MYR' => 'RM ',
    'PHP' => '₱',
    'THB' => '฿',
    _ => '$code ',
  };
}
