import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';

/// Recent transactions grouped by calendar date with category filter chips,
/// pastel category icons, and swipe-to-delete functionality.
class GroupedTransactionsList extends StatelessWidget {
  const GroupedTransactionsList({
    required this.transactions,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.onDeleteTransaction,
    super.key,
  });

  final List<TransactionModel> transactions;
  final TransactionCategory? selectedCategory;
  final ValueChanged<TransactionCategory?> onCategorySelected;
  final ValueChanged<TransactionModel> onDeleteTransaction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = _groupByDate(transactions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Recent Transactions',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
            ),
            if (selectedCategory != null) ...<Widget>[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => onCategorySelected(null),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Clear'),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: <Widget>[
              _CategoryFilterChip(
                label: 'All',
                selected: selectedCategory == null,
                onTap: () => onCategorySelected(null),
              ),
              const SizedBox(width: 8),
              for (final meta in AppCategories.all) ...<Widget>[
                _CategoryFilterChip(
                  label: meta.label,
                  icon: meta.icon,
                  selected: selectedCategory == meta.category,
                  onTap: () => onCategorySelected(
                    selectedCategory == meta.category ? null : meta.category,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (transactions.isEmpty)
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
                  selectedCategory == null
                      ? 'No transactions yet'
                      : 'No ${selectedCategory!.label} transactions',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Tap the + button below to add your first expense or income.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          )
        else
          for (final entry in grouped.entries) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 6, bottom: 8),
              child: Text(
                AppDateUtils.formatRelativeDay(entry.key),
                style: theme.textTheme.labelMedium,
              ),
            ),
            OwnWalletCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < entry.value.length; i++) ...<Widget>[
                    _SwipeableTransactionTile(
                      transaction: entry.value[i],
                      onDismissed: () => onDeleteTransaction(entry.value[i]),
                    ),
                    if (i < entry.value.length - 1)
                      const Divider(indent: 68, endIndent: 16),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  Map<DateTime, List<TransactionModel>> _groupByDate(
    List<TransactionModel> items,
  ) {
    final map = <DateTime, List<TransactionModel>>{};
    for (final tx in items) {
      final dayKey = DateTime(tx.date.year, tx.date.month, tx.date.day);
      map.putIfAbsent(dayKey, () => <TransactionModel>[]).add(tx);
    }
    return map;
  }
}

class _SwipeableTransactionTile extends StatelessWidget {
  const _SwipeableTransactionTile({
    required this.transaction,
    required this.onDismissed,
  });

  final TransactionModel transaction;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final brightness = theme.brightness;
    final meta = AppCategories.forCategory(transaction.category);

    return Dismissible(
      key: ValueKey<String>(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: ownTheme.expenseColor,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: meta.accent.background(brightness),
                shape: BoxShape.circle,
              ),
              child: Icon(
                meta.icon,
                size: 20,
                color: meta.accent.foreground(brightness),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.notes?.isNotEmpty == true
                        ? '${meta.label} • ${transaction.notes}'
                        : meta.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  CurrencyFormatter.formatSigned(
                    transaction.amount,
                    isIncome: transaction.isIncome,
                    currencyCode: transaction.currency.code,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: transaction.isIncome
                        ? ownTheme.incomeColor
                        : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  transaction.isIncome ? 'Received' : 'Paid',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: transaction.isIncome
                        ? ownTheme.incomeColor
                        : theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final selectedFg = theme.colorScheme.onPrimary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary
                : ownTheme.surfaceBorderColor,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? selectedFg
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? selectedFg
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
