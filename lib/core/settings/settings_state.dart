import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';

/// Immutable application settings state managed by [SettingsCubit].
class SettingsState extends Equatable {
  SettingsState({
    this.primaryCurrency = AppCurrency.usd,
    this.monthlyBudgetLimit = 0.0,
    this.themeMode = ThemeMode.system,
    Map<AppCurrency, double>? exchangeRates,
  }) : exchangeRates = Map<AppCurrency, double>.unmodifiable(
         exchangeRates ?? LocalStorageService.defaultExchangeRates,
       );

  final AppCurrency primaryCurrency;
  final double monthlyBudgetLimit;
  final ThemeMode themeMode;

  /// Exchange rates relative to 1 USD (e.g. `AZN: 1.70`, `EUR: 0.92`).
  final Map<AppCurrency, double> exchangeRates;

  bool get hasBudgetLimit => monthlyBudgetLimit > 0;

  /// Converts [amount] from [from] currency to [to] currency using [exchangeRates].
  double convert(
    double amount, {
    required AppCurrency from,
    required AppCurrency to,
  }) {
    if (from == to || amount == 0) return amount;
    final fromRate =
        exchangeRates[from] ??
        LocalStorageService.defaultExchangeRates[from] ??
        1.0;
    final toRate =
        exchangeRates[to] ??
        LocalStorageService.defaultExchangeRates[to] ??
        1.0;
    if (fromRate <= 0 || toRate <= 0) return amount;
    final amountInUsd = amount / fromRate;
    return amountInUsd * toRate;
  }

  /// Convenience helper converting [amount] into [primaryCurrency].
  double convertToPrimary(double amount, AppCurrency from) {
    return convert(amount, from: from, to: primaryCurrency);
  }

  SettingsState copyWith({
    AppCurrency? primaryCurrency,
    double? monthlyBudgetLimit,
    ThemeMode? themeMode,
    Map<AppCurrency, double>? exchangeRates,
  }) {
    return SettingsState(
      primaryCurrency: primaryCurrency ?? this.primaryCurrency,
      monthlyBudgetLimit: monthlyBudgetLimit ?? this.monthlyBudgetLimit,
      themeMode: themeMode ?? this.themeMode,
      exchangeRates: exchangeRates ?? this.exchangeRates,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    primaryCurrency,
    monthlyBudgetLimit,
    themeMode,
    exchangeRates,
  ];
}
