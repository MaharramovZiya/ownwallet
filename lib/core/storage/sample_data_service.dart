import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';

/// Populates realistic demo transactions and subscriptions for quick testing
/// and portfolio showcases.
abstract final class SampleDataService {
  static Future<void> loadSampleData({
    required FinanceCubit financeCubit,
    required SubscriptionCubit subscriptionCubit,
    required SettingsCubit settingsCubit,
    DateTime? referenceDate,
  }) async {
    final now = referenceDate ?? DateTime.now();
    final year = now.year;
    final month = now.month;

    DateTime dayInMonth(int day, [int hour = 12]) {
      final maxDay = DateTime(year, month + 1, 0).day;
      final clamped = day.clamp(1, maxDay);
      return DateTime(year, month, clamped, hour, 15);
    }

    if (!settingsCubit.state.hasBudgetLimit) {
      await settingsCubit.setMonthlyBudgetLimit(1800.0);
    }

    final demoTransactions = <TransactionModel>[
      TransactionModel(
        id: 'demo_tx_salary',
        title: 'Monthly Salary',
        amount: 3200.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.other,
        date: dayInMonth(1, 9),
        isExpense: false,
        notes: 'Direct deposit',
      ),
      TransactionModel(
        id: 'demo_tx_freelance',
        title: 'UI Design Sprint',
        amount: 450.00,
        currency: AppCurrency.eur,
        category: TransactionCategory.other,
        date: dayInMonth(14, 16),
        isExpense: false,
        notes: 'Client milestone',
      ),
      TransactionModel(
        id: 'demo_tx_groceries',
        title: 'Whole Foods Market',
        amount: 142.50,
        currency: AppCurrency.usd,
        category: TransactionCategory.food,
        date: dayInMonth(3, 18),
        isExpense: true,
        notes: 'Weekly groceries',
      ),
      TransactionModel(
        id: 'demo_tx_coffee',
        title: 'Specialty Coffee & Pastry',
        amount: 18.70,
        currency: AppCurrency.azn,
        category: TransactionCategory.food,
        date: dayInMonth(9, 10),
        isExpense: true,
      ),
      TransactionModel(
        id: 'demo_tx_transport',
        title: 'City Metro & Bolt Rides',
        amount: 64.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.transport,
        date: dayInMonth(11, 14),
        isExpense: true,
      ),
      TransactionModel(
        id: 'demo_tx_bills',
        title: 'Fiber Internet & Electricity',
        amount: 115.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.bills,
        date: dayInMonth(16, 11),
        isExpense: true,
      ),
      TransactionModel(
        id: 'demo_tx_shopping',
        title: 'Running Shoes',
        amount: 129.99,
        currency: AppCurrency.usd,
        category: TransactionCategory.shopping,
        date: dayInMonth(20, 19),
        isExpense: true,
        notes: 'Outlet sale',
      ),
      TransactionModel(
        id: 'demo_tx_cinema',
        title: 'IMAX Movie Night',
        amount: 38.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.entertainment,
        date: dayInMonth(23, 21),
        isExpense: true,
      ),
      TransactionModel(
        id: 'demo_tx_sub',
        title: 'Cloud Hosting Renewal',
        amount: 24.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.subscription,
        date: dayInMonth(25, 8),
        isExpense: true,
      ),
    ];

    for (final tx in demoTransactions) {
      await financeCubit.addTransaction(tx);
    }

    final demoSubscriptions = <SubscriptionModel>[
      SubscriptionModel(
        id: 'demo_sub_chatgpt',
        serviceName: 'ChatGPT Plus',
        amount: 20.00,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: now.add(const Duration(days: 1)),
        category: TransactionCategory.subscription,
        colorHex: '#10A37F',
        isActive: true,
        reminderDaysBefore: 3,
      ),
      SubscriptionModel(
        id: 'demo_sub_netflix',
        serviceName: 'Netflix',
        amount: 15.49,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: now.add(const Duration(days: 2)),
        category: TransactionCategory.entertainment,
        colorHex: '#E50914',
        isActive: true,
        reminderDaysBefore: 3,
      ),
      SubscriptionModel(
        id: 'demo_sub_spotify',
        serviceName: 'Spotify',
        amount: 10.99,
        currency: AppCurrency.eur,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: now.add(const Duration(days: 5)),
        category: TransactionCategory.entertainment,
        colorHex: '#1DB954',
        isActive: true,
        reminderDaysBefore: 3,
      ),
      SubscriptionModel(
        id: 'demo_sub_icloud',
        serviceName: 'iCloud+',
        amount: 35.88,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.yearly,
        nextBillingDate: now.add(const Duration(days: 18)),
        category: TransactionCategory.subscription,
        colorHex: '#007AFF',
        isActive: true,
        reminderDaysBefore: 7,
      ),
      SubscriptionModel(
        id: 'demo_sub_gym',
        serviceName: 'Gym Membership',
        amount: 65.00,
        currency: AppCurrency.azn,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: now.add(const Duration(days: 12)),
        category: TransactionCategory.other,
        colorHex: '#F97316',
        isActive: false,
        reminderDaysBefore: 3,
      ),
    ];

    for (final sub in demoSubscriptions) {
      await subscriptionCubit.addSubscription(sub);
    }

    financeCubit.selectMonth(DateTime(year, month));
  }
}
