import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/grouped_transactions_list.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/monthly_budget_card.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/upcoming_renewals_carousel.dart';

/// Main Home Dashboard displaying branding + currency pill, monthly budget
/// progress, 7-day upcoming renewals carousel, and grouped transactions.
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  Future<void> _showQuickBudgetDialog(
    BuildContext context,
    FinanceState state,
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

  Future<void> _handlePayNow(
    BuildContext context,
    SubscriptionModel sub,
  ) async {
    await context.read<SubscriptionCubit>().markSubscriptionAsPaid(sub);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Paid ${sub.serviceName} & added expense to Wallet'),
        ),
      );
  }

  Future<void> _handleDeleteTransaction(
    BuildContext context,
    TransactionModel tx,
  ) async {
    final financeCubit = context.read<FinanceCubit>();
    await financeCubit.deleteTransaction(tx.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${tx.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => financeCubit.addTransaction(tx),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, financeState) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
          children: <Widget>[
            _DashboardHeader(selectedMonth: financeState.selectedMonth),
            const SizedBox(height: AppConstants.spacingMd),
            MonthlyBudgetCard(
              state: financeState,
              onSetBudgetTap: () =>
                  _showQuickBudgetDialog(context, financeState),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            BlocBuilder<SubscriptionCubit, SubscriptionState>(
              builder: (context, subState) {
                return UpcomingRenewalsCarousel(
                  renewals: subState.upcomingRenewalsNext7Days,
                  onPayNow: (sub) => _handlePayNow(context, sub),
                );
              },
            ),
            const SizedBox(height: AppConstants.spacingLg),
            GroupedTransactionsList(
              transactions: financeState.filteredTransactions,
              selectedCategory: financeState.selectedCategory,
              onCategorySelected: (cat) =>
                  context.read<FinanceCubit>().selectCategory(cat),
              onDeleteTransaction: (tx) =>
                  _handleDeleteTransaction(context, tx),
            ),
          ],
        );
      },
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.selectedMonth});

  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(AppConstants.appName, style: theme.textTheme.headlineMedium),
              Text(
                AppDateUtils.formatMonthYear(selectedMonth),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const _CurrencySwitcherPill(),
      ],
    );
  }
}

class _CurrencySwitcherPill extends StatelessWidget {
  const _CurrencySwitcherPill();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (prev, curr) => prev.primaryCurrency != curr.primaryCurrency,
      builder: (context, settings) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: AppCurrency.values
                .map((currency) {
                  final selected = settings.primaryCurrency == currency;
                  return GestureDetector(
                    onTap: () => context
                        .read<SettingsCubit>()
                        .setPrimaryCurrency(currency),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        currency.code,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        );
      },
    );
  }
}
