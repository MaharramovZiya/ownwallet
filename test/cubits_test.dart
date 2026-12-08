import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';

void main() {
  late Directory tempDir;
  late LocalStorageService storage;
  late SettingsCubit settingsCubit;
  late FinanceCubit financeCubit;
  late SubscriptionCubit subscriptionCubit;

  final fixedNow = DateTime(2026, 6, 10, 12, 0);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ownwallet_cubits_test_');
    storage = await LocalStorageService.init(storagePath: tempDir.path);
    settingsCubit = SettingsCubit(storageService: storage);
    financeCubit = FinanceCubit(
      settingsCubit: settingsCubit,
      storageService: storage,
      initialMonth: fixedNow,
    );
    subscriptionCubit = SubscriptionCubit(
      financeCubit: financeCubit,
      settingsCubit: settingsCubit,
      storageService: storage,
      nowProvider: () => fixedNow,
    );
  });

  tearDown(() async {
    await subscriptionCubit.close();
    await financeCubit.close();
    await settingsCubit.close();
    await storage.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('SettingsCubit', () {
    test(
      'persists currency, budget, theme, and manual exchange rates',
      () async {
        await settingsCubit.setPrimaryCurrency(AppCurrency.azn);
        await settingsCubit.setMonthlyBudgetLimit(1500.0);
        await settingsCubit.setThemeMode(ThemeMode.dark);
        await settingsCubit.updateExchangeRate(AppCurrency.azn, 1.75);

        expect(settingsCubit.state.primaryCurrency, AppCurrency.azn);
        expect(settingsCubit.state.monthlyBudgetLimit, 1500.0);
        expect(settingsCubit.state.themeMode, ThemeMode.dark);
        expect(settingsCubit.state.exchangeRates[AppCurrency.azn], 1.75);
        expect(
          settingsCubit.state.convert(
            100,
            from: AppCurrency.usd,
            to: AppCurrency.azn,
          ),
          closeTo(175.0, 0.001),
        );

        // Verify persistence by reloading a fresh SettingsCubit from Hive.
        final reloaded = SettingsCubit(storageService: storage);
        expect(reloaded.state.primaryCurrency, AppCurrency.azn);
        expect(reloaded.state.monthlyBudgetLimit, 1500.0);
        expect(reloaded.state.themeMode, ThemeMode.dark);
        expect(reloaded.state.exchangeRates[AppCurrency.azn], 1.75);
        await reloaded.close();

        await settingsCubit.resetExchangeRates();
        expect(
          settingsCubit.state.exchangeRates[AppCurrency.azn],
          LocalStorageService.defaultExchangeRates[AppCurrency.azn],
        );

        // Ignore non-finite inputs and unknown stored currency codes.
        await settingsCubit.setMonthlyBudgetLimit(double.nan);
        await settingsCubit.updateExchangeRate(
          AppCurrency.eur,
          double.infinity,
        );
        expect(settingsCubit.state.monthlyBudgetLimit, 1500.0);
        expect(
          settingsCubit.state.exchangeRates[AppCurrency.eur],
          LocalStorageService.defaultExchangeRates[AppCurrency.eur],
        );

        await storage.settingsBox.put('exchange_rates', <String, dynamic>{
          'UNKNOWN': 99.0,
          'AZN': 1.72,
        });
        final rates = storage.getExchangeRates();
        expect(rates[AppCurrency.usd], 1.0);
        expect(rates[AppCurrency.azn], 1.72);
      },
    );
  });

  group('FinanceCubit', () {
    test('filters by month/category and computes income, expenses & remaining budget', () async {
      await settingsCubit.setPrimaryCurrency(AppCurrency.usd);
      await settingsCubit.setMonthlyBudgetLimit(500.0);

      await financeCubit.addTransaction(
        TransactionModel(
          id: 'tx-income',
          title: 'Salary',
          amount: 2000.0,
          currency: AppCurrency.usd,
          category: TransactionCategory.other,
          date: DateTime(2026, 6, 1),
          isExpense: false,
        ),
      );
      await financeCubit.addTransaction(
        TransactionModel(
          id: 'tx-food',
          title: 'Lunch',
          amount: 170.0, // 170 AZN = 100 USD at default 1.70 rate
          currency: AppCurrency.azn,
          category: TransactionCategory.food,
          date: DateTime(2026, 6, 5),
          isExpense: true,
        ),
      );
      await financeCubit.addTransaction(
        TransactionModel(
          id: 'tx-prev-month',
          title: 'Old Bill',
          amount: 80.0,
          currency: AppCurrency.usd,
          category: TransactionCategory.bills,
          date: DateTime(2026, 5, 20),
          isExpense: true,
        ),
      );

      expect(financeCubit.state.filteredTransactions, hasLength(2));
      expect(financeCubit.state.totalIncome, closeTo(2000.0, 0.001));
      expect(financeCubit.state.totalExpenses, closeTo(100.0, 0.001));
      expect(financeCubit.state.remainingMonthlyBudget, closeTo(400.0, 0.001));

      financeCubit.selectCategory(TransactionCategory.food);
      expect(financeCubit.state.filteredTransactions, hasLength(1));
      expect(financeCubit.state.filteredTransactions.first.id, 'tx-food');

      financeCubit.selectCategory(null);
      financeCubit.selectMonth(DateTime(2026, 5, 1));
      expect(financeCubit.state.filteredTransactions, hasLength(1));
      expect(financeCubit.state.totalExpenses, closeTo(80.0, 0.001));

      await financeCubit.deleteTransaction('tx-prev-month');
      expect(financeCubit.state.filteredTransactions, isEmpty);
    });
  });

  group('SubscriptionCubit', () {
    test('computes monthly recurring cost, upcoming 3-day renewals, and active/paused lists', () async {
      await settingsCubit.setPrimaryCurrency(AppCurrency.usd);

      final monthlyActive = SubscriptionModel(
        id: 'sub-netflix',
        serviceName: 'Netflix',
        amount: 15.0,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: DateTime(2026, 6, 12), // 2 days from fixedNow
        isActive: true,
      );
      final yearlyActive = SubscriptionModel(
        id: 'sub-icloud',
        serviceName: 'iCloud+',
        amount: 120.0, // 10.0 / month
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.yearly,
        nextBillingDate: DateTime(2026, 6, 20), // 10 days from fixedNow
        isActive: true,
      );
      final pausedSub = SubscriptionModel(
        id: 'sub-paused',
        serviceName: 'Paused Service',
        amount: 50.0,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: DateTime(2026, 6, 11), // within 3 days, but paused
        isActive: false,
      );

      await subscriptionCubit.addSubscription(monthlyActive);
      await subscriptionCubit.addSubscription(yearlyActive);
      await subscriptionCubit.addSubscription(pausedSub);

      expect(subscriptionCubit.state.activeSubscriptions, hasLength(2));
      expect(subscriptionCubit.state.pausedSubscriptions, hasLength(1));
      expect(
        subscriptionCubit.state.totalMonthlyRecurringCost,
        closeTo(25.0, 0.001),
      );
      expect(subscriptionCubit.state.upcomingRenewals, <SubscriptionModel>[
        monthlyActive,
      ]);

      await subscriptionCubit.toggleSubscriptionStatus('sub-netflix');
      expect(subscriptionCubit.state.activeSubscriptions, hasLength(1));
      expect(
        subscriptionCubit.state.totalMonthlyRecurringCost,
        closeTo(10.0, 0.001),
      );
    });

    test('markSubscriptionAsPaid creates expense in FinanceCubit and advances nextBillingDate', () async {
      final sub = SubscriptionModel(
        id: 'sub-spotify',
        serviceName: 'Spotify Premium',
        amount: 9.99,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: DateTime(2026, 1, 31),
        category: TransactionCategory.entertainment,
        isActive: true,
      );

      await subscriptionCubit.addSubscription(sub);
      final createdExpense = await subscriptionCubit.markSubscriptionAsPaid(
        sub,
        paidAt: fixedNow,
      );

      // Verify expense was automatically added to FinanceCubit.
      expect(financeCubit.state.allTransactions, contains(createdExpense));
      expect(createdExpense.title, 'Spotify Premium');
      expect(createdExpense.amount, 9.99);
      expect(createdExpense.isExpense, isTrue);
      expect(createdExpense.category, TransactionCategory.entertainment);

      // Verify nextBillingDate advanced cleanly with end-of-month clamping (Jan 31 -> Feb 28).
      final updatedSub = subscriptionCubit.state.subscriptions.firstWhere(
        (s) => s.id == 'sub-spotify',
      );
      expect(updatedSub.nextBillingDate, DateTime(2026, 2, 28));
    });
  });
}
