import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/models/budget_settings.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';

void main() {
  late Directory tempDir;
  late LocalStorageService storage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ownwallet_hive_test_');
    storage = await LocalStorageService.init(storagePath: tempDir.path);
  });

  tearDown(() async {
    await storage.close();
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('LocalStorageService — Transactions CRUD', () {
    test('saves, reads sorted newest-first, updates, and deletes', () async {
      final older = TransactionModel(
        id: 'tx-1',
        title: 'Coffee',
        amount: 6.50,
        currency: AppCurrency.azn,
        category: TransactionCategory.food,
        date: DateTime(2026, 5, 10, 9, 30, 15, 123, 456),
        isExpense: true,
        notes: 'Morning espresso',
      );
      final newer = TransactionModel(
        id: 'tx-2',
        title: 'Freelance Payout',
        amount: 1200.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.other,
        date: DateTime(2026, 5, 12, 14, 0),
        isExpense: false,
      );

      await storage.saveTransaction(older);
      await storage.saveTransaction(newer);

      final all = storage.getTransactions();
      expect(all, hasLength(2));
      expect(all.first, newer);
      expect(all.last, older);
      expect(storage.getTransactionById('tx-1'), older);

      final updated = older.copyWith(amount: 8.00, clearNotes: true);
      await storage.saveTransaction(updated);
      expect(storage.getTransactionById('tx-1')?.amount, 8.00);
      expect(storage.getTransactionById('tx-1')?.notes, isNull);

      await storage.deleteTransaction('tx-1');
      expect(storage.getTransactions(), hasLength(1));
      expect(storage.getTransactionById('tx-1'), isNull);
    });
  });

  group('LocalStorageService — Subscriptions CRUD', () {
    test('saves, sorts by nextBillingDate, filters active, and calculates equivalents', () async {
      final yearly = SubscriptionModel(
        id: 'sub-1',
        serviceName: 'iCloud+',
        amount: 120.0,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.yearly,
        nextBillingDate: DateTime(2026, 12, 1),
        category: TransactionCategory.subscription,
        colorHex: '#007AFF',
        isActive: true,
        reminderDaysBefore: 5,
      );
      final monthly = SubscriptionModel(
        id: 'sub-2',
        serviceName: 'Spotify',
        amount: 9.99,
        currency: AppCurrency.eur,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: DateTime(2026, 6, 1),
        category: TransactionCategory.entertainment,
        colorHex: '#1DB954',
        isActive: false,
        reminderDaysBefore: 2,
      );

      await storage.saveSubscription(yearly);
      await storage.saveSubscription(monthly);

      final all = storage.getSubscriptions();
      expect(all, hasLength(2));
      expect(all.first, monthly);
      expect(all.last, yearly);

      final active = storage.getActiveSubscriptions();
      expect(active, <SubscriptionModel>[yearly]);
      expect(yearly.monthlyEquivalentAmount, closeTo(10.0, 0.001));
      expect(monthly.yearlyEquivalentAmount, closeTo(119.88, 0.001));

      await storage.deleteSubscription('sub-2');
      expect(storage.getSubscriptions(), hasLength(1));
    });
  });

  group('LocalStorageService — Budget Settings', () {
    test(
      'returns defaults and persists monthly budget limit & primary currency',
      () async {
        expect(storage.getBudgetSettings(), const BudgetSettings());

        await storage.saveBudgetSettings(
          const BudgetSettings(
            monthlyBudgetLimit: 2500.0,
            primaryCurrency: AppCurrency.azn,
          ),
        );
        expect(
          storage.getBudgetSettings(),
          const BudgetSettings(
            monthlyBudgetLimit: 2500.0,
            primaryCurrency: AppCurrency.azn,
          ),
        );

        await storage.saveBudgetSettings(
          const BudgetSettings(
            monthlyBudgetLimit: -250.0,
            primaryCurrency: AppCurrency.usd,
          ),
        );
        expect(storage.getBudgetSettings().monthlyBudgetLimit, 0.0);

        await storage.updateMonthlyBudgetLimit(-50);
        await storage.updatePrimaryCurrency(AppCurrency.eur);

        final updated = storage.getBudgetSettings();
        expect(updated.monthlyBudgetLimit, 0.0);
        expect(updated.primaryCurrency, AppCurrency.eur);
      },
    );
  });
}
