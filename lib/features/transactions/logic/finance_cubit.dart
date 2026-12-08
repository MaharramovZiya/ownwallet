import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';

/// Manages transactions, month/category filtering, totals, and remaining monthly budget.
class FinanceCubit extends Cubit<FinanceState> {
  FinanceCubit({
    required SettingsCubit settingsCubit,
    LocalStorageService? storageService,
    DateTime? initialMonth,
  }) : _settingsCubit = settingsCubit,
       _storageService = storageService,
       super(
         _computeState(
           allTransactions:
               storageService?.getTransactions() ?? const <TransactionModel>[],
           selectedMonth: _normalizeMonth(initialMonth ?? DateTime.now()),
           selectedCategory: null,
           settings: settingsCubit.state,
         ),
       ) {
    _lastSettings = settingsCubit.state;
    _settingsSub = _settingsCubit.stream.listen((settings) {
      final prev = _lastSettings;
      _lastSettings = settings;
      if (prev.primaryCurrency != settings.primaryCurrency ||
          prev.monthlyBudgetLimit != settings.monthlyBudgetLimit ||
          prev.exchangeRates != settings.exchangeRates) {
        _recompute(settings: settings);
      }
    });
  }

  final SettingsCubit _settingsCubit;
  final LocalStorageService? _storageService;
  late SettingsState _lastSettings;
  late final StreamSubscription<SettingsState> _settingsSub;

  static DateTime _normalizeMonth(DateTime date) =>
      DateTime(date.year, date.month);

  void loadTransactions() {
    final items =
        _storageService?.getTransactions() ?? state.allTransactions.toList();
    _recompute(allTransactions: items);
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _storageService?.saveTransaction(transaction);
    final updated = <TransactionModel>[
      ...state.allTransactions.where((t) => t.id != transaction.id),
      transaction,
    ]..sort((a, b) => b.date.compareTo(a.date));
    _recompute(allTransactions: updated);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await addTransaction(transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await _storageService?.deleteTransaction(id);
    final updated = state.allTransactions
        .where((t) => t.id != id)
        .toList(growable: false);
    _recompute(allTransactions: updated);
  }

  void selectMonth(DateTime month) {
    final normalized = _normalizeMonth(month);
    if (normalized == state.selectedMonth) return;
    _recompute(selectedMonth: normalized);
  }

  void selectCategory(TransactionCategory? category) {
    if (category == state.selectedCategory) return;
    _recompute(selectedCategory: category, updateCategory: true);
  }

  void clearFilters() {
    _recompute(
      selectedMonth: _normalizeMonth(DateTime.now()),
      selectedCategory: null,
      updateCategory: true,
    );
  }

  void _recompute({
    List<TransactionModel>? allTransactions,
    DateTime? selectedMonth,
    TransactionCategory? selectedCategory,
    bool updateCategory = false,
    SettingsState? settings,
  }) {
    emit(
      _computeState(
        allTransactions: allTransactions ?? state.allTransactions,
        selectedMonth: selectedMonth ?? state.selectedMonth,
        selectedCategory: updateCategory
            ? selectedCategory
            : state.selectedCategory,
        settings: settings ?? _settingsCubit.state,
      ),
    );
  }

  static FinanceState _computeState({
    required List<TransactionModel> allTransactions,
    required DateTime selectedMonth,
    required TransactionCategory? selectedCategory,
    required SettingsState settings,
  }) {
    final sortedAll = List<TransactionModel>.from(allTransactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    final monthly = sortedAll
        .where(
          (t) =>
              t.date.year == selectedMonth.year &&
              t.date.month == selectedMonth.month,
        )
        .toList(growable: false);

    final filtered = selectedCategory == null
        ? monthly
        : monthly
              .where((t) => t.category == selectedCategory)
              .toList(growable: false);

    double totalIncome = 0.0;
    double totalExpenses = 0.0;
    final breakdown = <TransactionCategory, double>{};

    for (final tx in monthly) {
      final converted = settings.convertToPrimary(tx.amount, tx.currency);
      if (tx.isExpense) {
        totalExpenses += converted;
        breakdown[tx.category] = (breakdown[tx.category] ?? 0.0) + converted;
      } else {
        totalIncome += converted;
      }
    }

    return FinanceState(
      allTransactions: sortedAll,
      filteredTransactions: filtered,
      selectedMonth: selectedMonth,
      selectedCategory: selectedCategory,
      totalIncome: totalIncome,
      totalExpenses: totalExpenses,
      monthlyBudgetLimit: settings.monthlyBudgetLimit,
      primaryCurrency: settings.primaryCurrency,
      expenseByCategory: breakdown,
    );
  }

  @override
  Future<void> close() async {
    await _settingsSub.cancel();
    return super.close();
  }
}
