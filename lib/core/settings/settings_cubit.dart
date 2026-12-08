import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';

/// Manages primary currency, exchange rates, monthly budget limit, and theme mode.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({LocalStorageService? storageService})
    : _storageService = storageService,
      super(_loadInitialState(storageService));

  final LocalStorageService? _storageService;

  static SettingsState _loadInitialState(LocalStorageService? storage) {
    if (storage == null) return SettingsState();

    final budget = storage.getBudgetSettings();
    final rates = storage.getExchangeRates();
    final storedTheme =
        storage.settingsBox.get(AppConstants.themeModeKey) as String?;
    final themeMode = switch (storedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return SettingsState(
      primaryCurrency: budget.primaryCurrency,
      monthlyBudgetLimit: budget.monthlyBudgetLimit,
      themeMode: themeMode,
      exchangeRates: rates,
    );
  }

  Future<void> setPrimaryCurrency(AppCurrency currency) async {
    if (state.primaryCurrency == currency) return;
    emit(state.copyWith(primaryCurrency: currency));
    await _storageService?.updatePrimaryCurrency(currency);
  }

  Future<void> setMonthlyBudgetLimit(double limit) async {
    if (!limit.isFinite) return;
    final sanitized = limit < 0 ? 0.0 : limit;
    if (state.monthlyBudgetLimit == sanitized) return;
    emit(state.copyWith(monthlyBudgetLimit: sanitized));
    await _storageService?.updateMonthlyBudgetLimit(sanitized);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _storageService?.settingsBox.put(AppConstants.themeModeKey, value);
  }

  Future<void> toggleBrightness(Brightness currentBrightness) async {
    final nextMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(nextMode);
  }

  /// Manually edits the exchange rate for [currency] (units per 1 USD).
  Future<void> updateExchangeRate(
    AppCurrency currency,
    double ratePerUsd,
  ) async {
    if (!ratePerUsd.isFinite || ratePerUsd <= 0) return;
    final updated = Map<AppCurrency, double>.from(state.exchangeRates)
      ..[currency] = ratePerUsd;
    emit(state.copyWith(exchangeRates: updated));
    await _storageService?.saveExchangeRates(updated);
  }

  /// Restores default fallback exchange rates.
  Future<void> resetExchangeRates() async {
    emit(
      state.copyWith(exchangeRates: LocalStorageService.defaultExchangeRates),
    );
    await _storageService?.saveExchangeRates(
      LocalStorageService.defaultExchangeRates,
    );
  }
}
