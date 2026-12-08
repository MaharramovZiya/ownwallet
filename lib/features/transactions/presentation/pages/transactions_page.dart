import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/core/widgets/budget_limit_dialog.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/grouped_transactions_list.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/monthly_budget_card.dart';
import 'package:ownwallet/features/transactions/presentation/widgets/upcoming_renewals_carousel.dart';

/// Main Home Dashboard displaying greeting header + currency pill, emerald hero
/// balance card, quick action shortcuts, 7-day renewals, and grouped transactions.
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({
    this.onQuickAddExpense,
    this.onQuickAddIncome,
    this.onOpenSubscriptions,
    super.key,
  });

  final VoidCallback? onQuickAddExpense;
  final VoidCallback? onQuickAddIncome;
  final VoidCallback? onOpenSubscriptions;

  Future<void> _showQuickBudgetDialog(
    BuildContext context,
    FinanceState state,
  ) async {
    final result = await BudgetLimitDialog.show(
      context,
      currentLimit: state.monthlyBudgetLimit,
      currency: state.primaryCurrency,
    );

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
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 114),
          children: <Widget>[
            _DashboardHeader(selectedMonth: financeState.selectedMonth),
            const SizedBox(height: AppConstants.spacingMd),
            MonthlyBudgetCard(
              state: financeState,
              onSetBudgetTap: () =>
                  _showQuickBudgetDialog(context, financeState),
            ),
            const SizedBox(height: 12),
            _QuickActionsRow(
              onExpenseTap: onQuickAddExpense,
              onIncomeTap: onQuickAddIncome,
              onBudgetTap: () => _showQuickBudgetDialog(context, financeState),
              onRenewalsTap: onOpenSubscriptions,
            ),
            const SizedBox(height: 18),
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[AppColors.heroTealEnd, AppColors.heroTealStart],
            ),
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
              Text(
                '${_greeting()} • ${AppDateUtils.formatMonthYear(selectedMonth)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  AppConstants.appName,
                  maxLines: 1,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const _CurrencySwitcherPill(),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onExpenseTap,
    required this.onIncomeTap,
    required this.onBudgetTap,
    required this.onRenewalsTap,
  });

  final VoidCallback? onExpenseTap;
  final VoidCallback? onIncomeTap;
  final VoidCallback? onBudgetTap;
  final VoidCallback? onRenewalsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickActionItem(
            icon: Icons.north_east_rounded,
            label: 'Expense',
            onTap: onExpenseTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.south_west_rounded,
            label: 'Income',
            onTap: onIncomeTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.savings_outlined,
            label: 'Budget',
            onTap: onBudgetTap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionItem(
            icon: Icons.autorenew_rounded,
            label: 'Plans',
            onTap: onRenewalsTap,
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ownTheme.surfaceBorderColor),
          boxShadow: ownTheme.softCardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencySwitcherPill extends StatelessWidget {
  const _CurrencySwitcherPill();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (prev, curr) => prev.primaryCurrency != curr.primaryCurrency,
      builder: (context, settings) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ownTheme.surfaceBorderColor),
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
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        currency.code,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? (isDark ? AppColors.forestAccent : Colors.white)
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
