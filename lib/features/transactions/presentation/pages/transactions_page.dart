import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';

/// Transactions overview feature entry page.
class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final brightness = theme.brightness;

    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, state) {
        final currencyCode = state.primaryCurrency.code;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            OwnWalletCard(
              elevated: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Total Balance', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppConstants.spacingSm),
                  Text(
                    CurrencyFormatter.format(
                      state.netBalance,
                      currencyCode: currencyCode,
                    ),
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SummaryPill(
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
                        child: _SummaryPill(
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
            ),
            const SizedBox(height: AppConstants.spacingLg),
            Text('Categories', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppCategories.all
                  .map((category) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: category.accent.background(brightness),
                        borderRadius: BorderRadius.circular(
                          AppConstants.chipRadius,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            category.icon,
                            size: 16,
                            color: category.accent.foreground(brightness),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            category.label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: category.accent.foreground(brightness),
                            ),
                          ),
                        ],
                      ),
                    );
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: AppConstants.spacingLg),
            OwnWalletCard(
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No transactions yet',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your income and expenses will appear here once added.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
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
