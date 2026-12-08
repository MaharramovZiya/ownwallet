import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/analytics/data/export_helper.dart';
import 'package:ownwallet/features/analytics/presentation/widgets/category_donut_chart.dart';
import 'package:ownwallet/features/analytics/presentation/widgets/weekly_spending_bar_chart.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';

/// Financial analytics screen featuring interactive Donut & Bar charts
/// plus CSV / PDF financial report exports.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  bool _isExporting = false;

  Future<void> _exportCsv(
    BuildContext context,
    FinanceState financeState,
    SubscriptionState subState,
  ) async {
    setState(() => _isExporting = true);
    try {
      await ExportHelper.exportToCsvAndShare(
        transactions: financeState.filteredTransactions,
        activeSubscriptions: subState.activeSubscriptions,
        month: financeState.selectedMonth,
        primaryCurrency: financeState.primaryCurrency,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('CSV export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportPdf(
    BuildContext context,
    FinanceState financeState,
    SubscriptionState subState,
  ) async {
    setState(() => _isExporting = true);
    try {
      await ExportHelper.exportToPdfAndShare(
        transactions: financeState.filteredTransactions,
        activeSubscriptions: subState.activeSubscriptions,
        month: financeState.selectedMonth,
        primaryCurrency: financeState.primaryCurrency,
        totalIncome: financeState.totalIncome,
        totalExpenses: financeState.totalExpenses,
        monthlyRecurringCost: subState.totalMonthlyRecurringCost,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('PDF export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  List<double> _computeWeeklySpending(
    FinanceState financeState,
    SettingsState settings,
  ) {
    final totals = <double>[0.0, 0.0, 0.0, 0.0];
    for (final tx in financeState.allTransactions) {
      if (!tx.isExpense) continue;
      if (tx.date.year != financeState.selectedMonth.year ||
          tx.date.month != financeState.selectedMonth.month) {
        continue;
      }
      final weekIndex = ((tx.date.day - 1) ~/ 7).clamp(0, 3);
      totals[weekIndex] += settings.convertToPrimary(tx.amount, tx.currency);
    }
    return totals;
  }

  Map<TransactionCategory, double> _mergeBreakdownWithSubscriptions(
    FinanceState financeState,
    SubscriptionState subState,
  ) {
    final merged = Map<TransactionCategory, double>.from(
      financeState.expenseByCategory,
    );
    if (subState.totalMonthlyRecurringCost > 0) {
      merged[TransactionCategory.subscription] =
          (merged[TransactionCategory.subscription] ?? 0.0) +
          subState.totalMonthlyRecurringCost;
    }
    return merged;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<FinanceCubit, FinanceState>(
      builder: (context, financeState) {
        return BlocBuilder<SubscriptionCubit, SubscriptionState>(
          builder: (context, subState) {
            final settings = context.watch<SettingsCubit>().state;
            final currencyCode = financeState.primaryCurrency.code;
            final mergedBreakdown = _mergeBreakdownWithSubscriptions(
              financeState,
              subState,
            );
            final weeklyTotals = _computeWeeklySpending(financeState, settings);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
              children: <Widget>[
                // Month Switcher
                OwnWalletCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () {
                          final m = financeState.selectedMonth;
                          context.read<FinanceCubit>().selectMonth(
                            DateTime(m.year, m.month - 1),
                          );
                        },
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Text(
                          AppDateUtils.formatMonthYear(
                            financeState.selectedMonth,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () {
                          final m = financeState.selectedMonth;
                          context.read<FinanceCubit>().selectMonth(
                            DateTime(m.year, m.month + 1),
                          );
                        },
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                CategoryDonutChart(
                  breakdown: mergedBreakdown,
                  currencyCode: currencyCode,
                ),
                const SizedBox(height: AppConstants.spacingMd),
                WeeklySpendingBarChart(
                  weeklyTotals: weeklyTotals,
                  currencyCode: currencyCode,
                ),
                const SizedBox(height: AppConstants.spacingMd),
                // Export Report Card
                OwnWalletCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Export Report', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Share monthly transactions & active subscriptions as CSV or PDF.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isExporting
                                  ? null
                                  : () => _exportCsv(
                                      context,
                                      financeState,
                                      subState,
                                    ),
                              icon: const Icon(
                                Icons.table_chart_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'CSV',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: _isExporting
                                  ? null
                                  : () => _exportPdf(
                                      context,
                                      financeState,
                                      subState,
                                    ),
                              icon: const Icon(
                                Icons.picture_as_pdf_outlined,
                                size: 18,
                              ),
                              label: const Text(
                                'PDF',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
