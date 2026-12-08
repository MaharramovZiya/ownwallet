import 'package:intl/intl.dart';
import 'package:ownwallet/core/constants/app_constants.dart';

/// Multi-currency formatting utility for OwnWallet.
///
/// Supports standard monetary display, signed deltas (`+$120.00` / `-$14.99`),
/// and compact chart axis labels (`$1.2K`).
abstract final class CurrencyFormatter {
  static const Map<String, String> _symbols = <String, String>{
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'AZN': '₼',
    'TRY': '₺',
  };

  /// Returns the display symbol for a currency ISO code (e.g. `USD` -> `$`).
  static String symbolFor(String currencyCode) {
    return _symbols[currencyCode.toUpperCase()] ?? currencyCode.toUpperCase();
  }

  /// Formats [amount] with currency symbol and thousand separators.
  ///
  /// Example: `format(1250.5, currencyCode: 'USD')` -> `$1,250.50`.
  static String format(
    num amount, {
    String currencyCode = AppConstants.defaultCurrencyCode,
    int decimalDigits = 2,
    String locale = 'en_US',
  }) {
    final symbol = symbolFor(currencyCode);
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats [amount] with an explicit `+` or `-` sign for transaction lists.
  ///
  /// Example: `formatSigned(42.5, isIncome: true)` -> `+$42.50`.
  static String formatSigned(
    num amount, {
    required bool isIncome,
    String currencyCode = AppConstants.defaultCurrencyCode,
    int decimalDigits = 2,
  }) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${format(
      amount.abs(),
      currencyCode: currencyCode,
      decimalDigits: decimalDigits,
    )}';
  }

  /// Formats large values compactly for charts and summary pills.
  ///
  /// Example: `formatCompact(14500)` -> `$14.5K`.
  static String formatCompact(
    num amount, {
    String currencyCode = AppConstants.defaultCurrencyCode,
    String locale = 'en_US',
  }) {
    final symbol = symbolFor(currencyCode);
    final formatter = NumberFormat.compactCurrency(
      locale: locale,
      symbol: symbol,
      decimalDigits: 1,
    );
    return formatter.format(amount);
  }
}
