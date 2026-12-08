import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';

/// Top dashboard card displaying remaining balance, animated monthly budget
/// progress bar (spent vs. limit), and income/expense summary pills.
class MonthlyBudgetCard extends StatelessWidget {
  const MonthlyBudgetCard({
    required this.state,
    required this.onSetBudgetTap,
    super.key,
  });

  final FinanceState state;
  final VoidCallback onSetBudgetTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final currencyCode = state.primaryCurrency.code;
    final hasLimit = state.monthlyBudgetLimit > 0;
    final isOverBudget = state.isOverBudget;

    final progressColor = isOverBudget
        ? ownTheme.expenseColor
        : (state.budgetUsageRatio > 0.8
              ? ownTheme.warningColor
              : theme.colorScheme.primary);

    return OwnWalletCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  hasLimit ? 'Remaining Budget' : 'Net Balance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onSetBudgetTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        hasLimit ? Icons.tune_rounded : Icons.add_rounded,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hasLimit ? 'Edit Limit' : 'Set Budget',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: FittedBox(
              key: ValueKey<String>(
                '${currencyCode}_${hasLimit ? state.remainingMonthlyBudget : state.netBalance}',
              ),
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyFormatter.format(
                  hasLimit ? state.remainingMonthlyBudget : state.netBalance,
                  currencyCode: currencyCode,
                ),
                maxLines: 1,
                style: theme.textTheme.displayMedium?.copyWith(
                  color: isOverBudget ? ownTheme.expenseColor : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  'Spent ${CurrencyFormatter.format(state.totalExpenses, currencyCode: currencyCode)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  hasLimit
                      ? 'Limit ${CurrencyFormatter.format(state.monthlyBudgetLimit, currencyCode: currencyCode)}'
                      : 'No monthly limit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isOverBudget
                        ? ownTheme.expenseColor
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0,
                end: hasLimit ? state.budgetUsageRatio : 0,
              ),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                );
              },
            ),
          ),
          if (isOverBudget) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: ownTheme.expenseColor,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Exceeded monthly budget by ${CurrencyFormatter.format(state.totalExpenses - state.monthlyBudgetLimit, currencyCode: currencyCode)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: ownTheme.expenseColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppConstants.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: _FlowPill(
                  label: 'Income',
                  amount: CurrencyFormatter.formatSigned(
                    state.totalIncome,
                    isIncome: true,
                    currencyCode: currencyCode,
                  ),
                  background: ownTheme.incomeSoftColor,
                  foreground: ownTheme.incomeColor,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FlowPill(
                  label: 'Expenses',
                  amount: CurrencyFormatter.formatSigned(
                    state.totalExpenses,
                    isIncome: false,
                    currencyCode: currencyCode,
                  ),
                  background: ownTheme.expenseSoftColor,
                  foreground: ownTheme.expenseColor,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowPill extends StatelessWidget {
  const _FlowPill({
    required this.label,
    required this.amount,
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final String label;
  final String amount;
  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 14, color: foreground),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
