import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/budget_settings.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';

/// Lightweight Hive-backed local storage service for OwnWallet.
///
/// Handles CRUD operations for transactions, subscriptions, and user budget
/// settings (monthly budget limit and primary currency).
class LocalStorageService {
  LocalStorageService({
    required this._transactionsBox,
    required this._subscriptionsBox,
    required this._settingsBox,
  });

  final Box<TransactionModel> _transactionsBox;
  final Box<SubscriptionModel> _subscriptionsBox;
  final Box<dynamic> _settingsBox;

  Box<dynamic> get settingsBox => _settingsBox;

  bool get isOpen =>
      _transactionsBox.isOpen &&
      _subscriptionsBox.isOpen &&
      _settingsBox.isOpen;

  /// Registers all Hive adapters idempotently.
  static void registerAdapters() {
    if (!Hive.isAdapterRegistered(HiveTypeIds.appCurrency)) {
      Hive.registerAdapter(AppCurrencyAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.transactionCategory)) {
      Hive.registerAdapter(TransactionCategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.billingCycle)) {
      Hive.registerAdapter(BillingCycleAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.transactionModel)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }
    if (!Hive.isAdapterRegistered(HiveTypeIds.subscriptionModel)) {
      Hive.registerAdapter(SubscriptionModelAdapter());
    }
  }

  /// Initializes Hive, registers adapters, and opens all required boxes.
  ///
  /// Pass [storagePath] in unit tests to use an isolated temporary directory
  /// instead of `Hive.initFlutter()`.
  static Future<LocalStorageService> init({String? storagePath}) async {
    if (storagePath != null) {
      Hive.init(storagePath);
    } else {
      await Hive.initFlutter();
    }

    registerAdapters();

    final transactionsBox = await Hive.openBox<TransactionModel>(
      AppConstants.transactionsBox,
    );
    final subscriptionsBox = await Hive.openBox<SubscriptionModel>(
      AppConstants.subscriptionsBox,
    );
    final settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);

    return LocalStorageService(
      transactionsBox: transactionsBox,
      subscriptionsBox: subscriptionsBox,
      settingsBox: settingsBox,
    );
  }

  // ---------------------------------------------------------------------------
  // Transactions CRUD
  // ---------------------------------------------------------------------------

  /// Returns all transactions sorted by date (newest first).
  List<TransactionModel> getTransactions() {
    final items = _transactionsBox.values.toList(growable: false);
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  TransactionModel? getTransactionById(String id) => _transactionsBox.get(id);

  /// Creates a new transaction or updates an existing one with the same [id].
  Future<void> saveTransaction(TransactionModel transaction) async {
    await _transactionsBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionsBox.delete(id);
  }

  Future<void> clearTransactions() async {
    await _transactionsBox.clear();
  }

  Stream<BoxEvent> watchTransactions() => _transactionsBox.watch();

  // ---------------------------------------------------------------------------
  // Subscriptions CRUD
  // ---------------------------------------------------------------------------

  /// Returns all subscriptions sorted by [nextBillingDate] (soonest first).
  List<SubscriptionModel> getSubscriptions() {
    final items = _subscriptionsBox.values.toList(growable: false);
    items.sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
    return items;
  }

  /// Returns only active subscriptions sorted by [nextBillingDate].
  List<SubscriptionModel> getActiveSubscriptions() {
    return getSubscriptions().where((s) => s.isActive).toList(growable: false);
  }

  SubscriptionModel? getSubscriptionById(String id) =>
      _subscriptionsBox.get(id);

  /// Creates a new subscription or updates an existing one with the same [id].
  Future<void> saveSubscription(SubscriptionModel subscription) async {
    await _subscriptionsBox.put(subscription.id, subscription);
  }

  Future<void> deleteSubscription(String id) async {
    await _subscriptionsBox.delete(id);
  }

  Future<void> clearSubscriptions() async {
    await _subscriptionsBox.clear();
  }

  Stream<BoxEvent> watchSubscriptions() => _subscriptionsBox.watch();

  // ---------------------------------------------------------------------------
  // User Budget Settings (Monthly Budget Limit & Primary Currency)
  // ---------------------------------------------------------------------------

  BudgetSettings getBudgetSettings() {
    final rawLimit = _settingsBox.get(AppConstants.monthlyBudgetLimitKey);
    final rawCurrency =
        _settingsBox.get(AppConstants.currencyCodeKey) as String?;

    return BudgetSettings(
      monthlyBudgetLimit: rawLimit is num ? rawLimit.toDouble() : 0.0,
      primaryCurrency: AppCurrency.fromCode(rawCurrency),
    );
  }

  Future<void> saveBudgetSettings(BudgetSettings settings) async {
    final sanitizedLimit = settings.monthlyBudgetLimit < 0
        ? 0.0
        : settings.monthlyBudgetLimit;
    await Future.wait(<Future<void>>[
      _settingsBox.put(AppConstants.monthlyBudgetLimitKey, sanitizedLimit),
      _settingsBox.put(
        AppConstants.currencyCodeKey,
        settings.primaryCurrency.code,
      ),
    ]);
  }

  Future<void> updateMonthlyBudgetLimit(double limit) async {
    final sanitized = limit < 0 ? 0.0 : limit;
    await _settingsBox.put(AppConstants.monthlyBudgetLimitKey, sanitized);
  }

  Future<void> updatePrimaryCurrency(AppCurrency currency) async {
    await _settingsBox.put(AppConstants.currencyCodeKey, currency.code);
  }

  /// Default fallback exchange rates relative to 1 USD.
  static const Map<AppCurrency, double> defaultExchangeRates =
      <AppCurrency, double>{
        AppCurrency.usd: 1.0,
        AppCurrency.azn: 1.70,
        AppCurrency.eur: 0.92,
      };

  Map<AppCurrency, double> getExchangeRates() {
    final raw = _settingsBox.get(AppConstants.exchangeRatesKey);
    final result = Map<AppCurrency, double>.from(defaultExchangeRates);
    if (raw is Map) {
      for (final entry in raw.entries) {
        final currency = AppCurrency.tryFromCode(entry.key?.toString());
        final value = entry.value;
        if (currency != null && value is num && value.isFinite && value > 0) {
          result[currency] = value.toDouble();
        }
      }
    }
    return Map<AppCurrency, double>.unmodifiable(result);
  }

  Future<void> saveExchangeRates(Map<AppCurrency, double> rates) async {
    final serialized = <String, double>{
      for (final entry in rates.entries)
        if (entry.value > 0) entry.key.code: entry.value,
    };
    await _settingsBox.put(AppConstants.exchangeRatesKey, serialized);
  }

  Stream<BoxEvent> watchSettings() => _settingsBox.watch();

  /// Closes all Hive boxes managed by this service.
  Future<void> close() async {
    await Future.wait(<Future<void>>[
      if (_transactionsBox.isOpen) _transactionsBox.close(),
      if (_subscriptionsBox.isOpen) _subscriptionsBox.close(),
      if (_settingsBox.isOpen) _settingsBox.close(),
    ]);
  }
}
