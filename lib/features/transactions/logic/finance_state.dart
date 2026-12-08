import 'package:equatable/equatable.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';

/// Immutable state managed by [FinanceCubit].
class FinanceState extends Equatable {
  FinanceState({
    required List<TransactionModel> allTransactions,
    required List<TransactionModel> filteredTransactions,
    required this.selectedMonth,
    this.selectedCategory,
    this.totalIncome = 0.0,
    this.totalExpenses = 0.0,
    this.monthlyBudgetLimit = 0.0,
    this.primaryCurrency = AppCurrency.usd,
    Map<TransactionCategory, double>? expenseByCategory,
  }) : allTransactions = List<TransactionModel>.unmodifiable(allTransactions),
       filteredTransactions = List<TransactionModel>.unmodifiable(
         filteredTransactions,
       ),
       expenseByCategory = Map<TransactionCategory, double>.unmodifiable(
         expenseByCategory ?? const <TransactionCategory, double>{},
       );

  final List<TransactionModel> allTransactions;
  final List<TransactionModel> filteredTransactions;
  final DateTime selectedMonth;
  final TransactionCategory? selectedCategory;
  final double totalIncome;
  final double totalExpenses;
  final double monthlyBudgetLimit;
  final AppCurrency primaryCurrency;
  final Map<TransactionCategory, double> expenseByCategory;

  double get netBalance => totalIncome - totalExpenses;

  /// Remaining budget for [selectedMonth] in [primaryCurrency].
  /// Returns `0.0` when no monthly budget limit is configured.
  double get remainingMonthlyBudget =>
      monthlyBudgetLimit > 0 ? monthlyBudgetLimit - totalExpenses : 0.0;

  bool get isOverBudget =>
      monthlyBudgetLimit > 0 && totalExpenses > monthlyBudgetLimit;

  double get budgetUsageRatio => monthlyBudgetLimit > 0
      ? (totalExpenses / monthlyBudgetLimit).clamp(0.0, 1.0)
      : 0.0;

  @override
  List<Object?> get props => <Object?>[
    allTransactions,
    filteredTransactions,
    selectedMonth,
    selectedCategory,
    totalIncome,
    totalExpenses,
    monthlyBudgetLimit,
    primaryCurrency,
    expenseByCategory,
  ];
}
