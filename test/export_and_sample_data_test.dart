import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/storage/sample_data_service.dart';
import 'package:ownwallet/features/analytics/data/export_helper.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';

void main() {
  group('ExportHelper', () {
    final sampleTransactions = <TransactionModel>[
      TransactionModel(
        id: 't1',
        title: 'Whole Foods',
        amount: 84.50,
        currency: AppCurrency.usd,
        category: TransactionCategory.food,
        date: DateTime(2026, 6, 4),
        isExpense: true,
        notes: 'Groceries',
      ),
      TransactionModel(
        id: 't2',
        title: 'Salary',
        amount: 3000.00,
        currency: AppCurrency.usd,
        category: TransactionCategory.other,
        date: DateTime(2026, 6, 1),
        isExpense: false,
      ),
    ];

    final sampleSubscriptions = <SubscriptionModel>[
      SubscriptionModel(
        id: 's1',
        serviceName: 'Netflix',
        amount: 15.49,
        currency: AppCurrency.usd,
        billingCycle: BillingCycle.monthly,
        nextBillingDate: DateTime(2026, 6, 15),
        category: TransactionCategory.entertainment,
      ),
    ];

    test('buildCsvContent encodes transactions and active subscriptions', () {
      final content = ExportHelper.buildCsvContent(
        transactions: sampleTransactions,
        activeSubscriptions: sampleSubscriptions,
        month: DateTime(2026, 6),
        primaryCurrency: AppCurrency.usd,
      );

      expect(content, contains('OwnWallet Financial Report'));
      expect(content, contains('Whole Foods'));
      expect(content, contains('84.50'));
      expect(content, contains('ACTIVE SUBSCRIPTIONS'));
      expect(content, contains('Netflix'));
      expect(content, contains('15.49'));
    });

    test('buildPdfBytes generates a valid PDF document', () async {
      final bytes = await ExportHelper.buildPdfBytes(
        transactions: sampleTransactions,
        activeSubscriptions: sampleSubscriptions,
        month: DateTime(2026, 6),
        primaryCurrency: AppCurrency.usd,
        totalIncome: 3000.0,
        totalExpenses: 84.50,
        monthlyRecurringCost: 15.49,
      );

      expect(bytes, isNotEmpty);
      final header = ascii.decode(bytes.sublist(0, 5));
      expect(header, '%PDF-');
    });

    test('handles empty transactions and subscriptions gracefully', () async {
      final csvContent = ExportHelper.buildCsvContent(
        transactions: const <TransactionModel>[],
        activeSubscriptions: const <SubscriptionModel>[],
        month: DateTime(2026, 6),
        primaryCurrency: AppCurrency.azn,
      );
      expect(csvContent, contains('OwnWallet Financial Report'));
      expect(csvContent, contains('AZN'));

      final pdfBytes = await ExportHelper.buildPdfBytes(
        transactions: const <TransactionModel>[],
        activeSubscriptions: const <SubscriptionModel>[],
        month: DateTime(2026, 6),
        primaryCurrency: AppCurrency.azn,
        totalIncome: 0,
        totalExpenses: 0,
        monthlyRecurringCost: 0,
      );
      expect(pdfBytes, isNotEmpty);
      expect(ascii.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('SampleDataService', () {
    test('populates realistic transactions, subscriptions, and budget idempotently', () async {
      final fixedNow = DateTime(2026, 6, 10, 12, 0);
      final settingsCubit = SettingsCubit();
      final financeCubit = FinanceCubit(
        settingsCubit: settingsCubit,
        initialMonth: fixedNow,
      );
      final subscriptionCubit = SubscriptionCubit(
        financeCubit: financeCubit,
        settingsCubit: settingsCubit,
        nowProvider: () => fixedNow,
      );

      await SampleDataService.loadSampleData(
        financeCubit: financeCubit,
        subscriptionCubit: subscriptionCubit,
        settingsCubit: settingsCubit,
        referenceDate: fixedNow,
      );

      expect(settingsCubit.state.monthlyBudgetLimit, 1800.0);
      expect(
        financeCubit.state.allTransactions.length,
        greaterThanOrEqualTo(8),
      );
      expect(subscriptionCubit.state.activeSubscriptions, hasLength(4));
      expect(subscriptionCubit.state.pausedSubscriptions, hasLength(1));
      expect(subscriptionCubit.state.upcomingRenewals, hasLength(2));

      // Calling a second time should remain idempotent (same counts).
      final countBefore = financeCubit.state.allTransactions.length;
      await SampleDataService.loadSampleData(
        financeCubit: financeCubit,
        subscriptionCubit: subscriptionCubit,
        settingsCubit: settingsCubit,
        referenceDate: fixedNow,
      );
      expect(financeCubit.state.allTransactions.length, countBefore);

      await subscriptionCubit.close();
      await financeCubit.close();
      await settingsCubit.close();
    });
  });
}
