/// Core application constants: layout radii, spacing, Hive box names, and defaults.
abstract final class AppConstants {
  static const String appName = 'OwnWallet';
  static const String appTagline = 'Personal Finance & Subscription Tracker';

  // Design Tokens — Radii
  static const double cardRadius = 20.0;
  static const double buttonRadius = 16.0;
  static const double inputRadius = 16.0;
  static const double chipRadius = 12.0;
  static const double sheetRadius = 28.0;

  // Design Tokens — Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;

  // Hive Box Names
  static const String transactionsBox = 'transactions_box';
  static const String subscriptionsBox = 'subscriptions_box';
  static const String settingsBox = 'settings_box';

  // Hive Settings Keys
  static const String themeModeKey = 'theme_mode';
  static const String currencyCodeKey = 'primary_currency';
  static const String monthlyBudgetLimitKey = 'monthly_budget_limit';
  static const String exchangeRatesKey = 'exchange_rates';

  // Default Currency
  static const String defaultCurrencyCode = 'USD';

  // Supported Currencies
  static const List<String> supportedCurrencies = <String>['AZN', 'USD', 'EUR'];
}
