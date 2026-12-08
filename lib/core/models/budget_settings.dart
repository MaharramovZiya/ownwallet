import 'package:equatable/equatable.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// User budget preferences stored locally in Hive.
class BudgetSettings extends Equatable {
  const BudgetSettings({
    this.monthlyBudgetLimit = 0.0,
    this.primaryCurrency = AppCurrency.usd,
  });

  final double monthlyBudgetLimit;
  final AppCurrency primaryCurrency;

  bool get hasBudgetLimit => monthlyBudgetLimit > 0;

  BudgetSettings copyWith({
    double? monthlyBudgetLimit,
    AppCurrency? primaryCurrency,
  }) {
    return BudgetSettings(
      monthlyBudgetLimit: monthlyBudgetLimit ?? this.monthlyBudgetLimit,
      primaryCurrency: primaryCurrency ?? this.primaryCurrency,
    );
  }

  @override
  List<Object?> get props => <Object?>[monthlyBudgetLimit, primaryCurrency];
}
