import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/category_constants.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';

/// Interactive fl_chart Donut Chart showing expense breakdown by category
/// (including recurring Subscriptions) with smooth touch animations.
class CategoryDonutChart extends StatefulWidget {
  const CategoryDonutChart({
    required this.breakdown,
    required this.currencyCode,
    super.key,
  });

  final Map<TransactionCategory, double> breakdown;
  final String currencyCode;

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    final entries = widget.breakdown.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final total = entries.fold<double>(0.0, (sum, e) => sum + e.value);

    final validTouched = _touchedIndex >= 0 && _touchedIndex < entries.length
        ? entries[_touchedIndex]
        : null;

    return OwnWalletCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Spending by Category', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Includes expenses & active monthly subscriptions',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          if (entries.isEmpty || total <= 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.donut_large_rounded,
                      size: 40,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No spending data yet',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add expenses or load sample data in Settings.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            if (_touchedIndex != -1) {
                              setState(() => _touchedIndex = -1);
                            }
                            return;
                          }
                          final idx =
                              response.touchedSection!.touchedSectionIndex;
                          if (idx != _touchedIndex) {
                            setState(() => _touchedIndex = idx);
                          }
                        },
                      ),
                      sectionsSpace: 3,
                      centerSpaceRadius: 62,
                      sections: List<PieChartSectionData>.generate(
                        entries.length,
                        (index) {
                          final entry = entries[index];
                          final meta = AppCategories.forCategory(entry.key);
                          final isTouched = index == _touchedIndex;
                          final percent = (entry.value / total) * 100;

                          return PieChartSectionData(
                            color: meta.accent.foreground(brightness),
                            value: entry.value,
                            radius: isTouched ? 44 : 36,
                            title: percent >= 10
                                ? '${percent.toStringAsFixed(0)}%'
                                : '',
                            titleStyle: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          );
                        },
                      ),
                    ),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  ),
                  SizedBox(
                    width: 112,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          validTouched?.key.label ?? 'Total',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            CurrencyFormatter.format(
                              validTouched?.value ?? total,
                              currencyCode: widget.currencyCode,
                            ),
                            maxLines: 1,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (int i = 0; i < entries.length; i++) ...<Widget>[
              _LegendRow(
                meta: AppCategories.forCategory(entries[i].key),
                amount: entries[i].value,
                percentage: (entries[i].value / total) * 100,
                currencyCode: widget.currencyCode,
                highlighted: i == _touchedIndex,
                onTap: () =>
                    setState(() => _touchedIndex = _touchedIndex == i ? -1 : i),
              ),
              if (i < entries.length - 1) const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.meta,
    required this.amount,
    required this.percentage,
    required this.currencyCode,
    required this.highlighted,
    required this.onTap,
  });

  final CategoryMeta meta;
  final double amount;
  final double percentage;
  final String currencyCode;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: highlighted
              ? meta.accent.background(brightness)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: meta.accent.background(brightness),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                meta.icon,
                size: 16,
                color: meta.accent.foreground(brightness),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Text(
                meta.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  CurrencyFormatter.format(amount, currencyCode: currencyCode),
                  maxLines: 1,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
