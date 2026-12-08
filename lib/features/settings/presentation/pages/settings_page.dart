import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';

/// Settings screen for primary currency, monthly budget limit, theme mode,
/// and exchange rate management.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _showBudgetDialog(
    BuildContext context,
    SettingsState state,
  ) async {
    final controller = TextEditingController(
      text: state.monthlyBudgetLimit > 0
          ? state.monthlyBudgetLimit.toStringAsFixed(0)
          : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Monthly Budget Limit'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              prefixText: '${state.primaryCurrency.symbol} ',
              hintText: 'e.g. 1500',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsed =
                    double.tryParse(controller.text.replaceAll(',', '.')) ??
                    0.0;
                Navigator.of(dialogContext).pop(parsed);
              },
              style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (result != null && context.mounted) {
      await context.read<SettingsCubit>().setMonthlyBudgetLimit(result);
    }
  }

  Future<void> _showRateDialog(
    BuildContext context,
    AppCurrency currency,
    double currentRate,
  ) async {
    final controller = TextEditingController(
      text: currentRate.toStringAsFixed(2),
    );
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('1 USD to ${currency.code}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'Exchange rate (${currency.code})',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsed = double.tryParse(
                  controller.text.replaceAll(',', '.'),
                );
                if (parsed != null && parsed > 0) {
                  Navigator.of(dialogContext).pop(parsed);
                }
              },
              style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (result != null && context.mounted) {
      await context.read<SettingsCubit>().updateExchangeRate(currency, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final cubit = context.read<SettingsCubit>();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
          children: <Widget>[
            Text('Preferences', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            OwnWalletCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Primary Currency', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: AppCurrency.values
                        .map((currency) {
                          final selected = state.primaryCurrency == currency;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: GestureDetector(
                                onTap: () => cubit.setPrimaryCurrency(currency),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? theme.colorScheme.primary
                                        : theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${currency.symbol} ${currency.code}',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: selected
                                          ? Colors.white
                                          : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => _showBudgetDialog(context, state),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Monthly Budget Limit',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.hasBudgetLimit
                                    ? CurrencyFormatter.format(
                                        state.monthlyBudgetLimit,
                                        currencyCode:
                                            state.primaryCurrency.code,
                                      )
                                    : 'Not set',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Text('Appearance', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            OwnWalletCard(
              child: Row(
                children: ThemeMode.values
                    .map((mode) {
                      final selected = state.themeMode == mode;
                      final label = switch (mode) {
                        ThemeMode.system => 'System',
                        ThemeMode.light => 'Light',
                        ThemeMode.dark => 'Dark',
                      };
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () => cubit.setThemeMode(mode),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                label,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: selected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Exchange Rates (1 USD)',
                  style: theme.textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: cubit.resetExchangeRates,
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OwnWalletCard(
              child: Column(
                children: <Widget>[
                  for (final currency in <AppCurrency>[
                    AppCurrency.azn,
                    AppCurrency.eur,
                  ]) ...<Widget>[
                    InkWell(
                      onTap: () => _showRateDialog(
                        context,
                        currency,
                        state.exchangeRates[currency] ?? 1.0,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              '${currency.code} (${currency.displayName})',
                              style: theme.textTheme.titleMedium,
                            ),
                            Row(
                              children: <Widget>[
                                Text(
                                  (state.exchangeRates[currency] ?? 1.0)
                                      .toStringAsFixed(2),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (currency != AppCurrency.eur) const Divider(),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
