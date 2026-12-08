import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/features/transactions/logic/finance_state.dart';

/// Signature deep-emerald hero balance card inspired by modern fintech UI.
///
/// Displays remaining budget or net balance with a privacy eye toggle,
/// subtle curved arc accents, animated budget usage bar, and an income/expense
/// summary strip.
class MonthlyBudgetCard extends StatefulWidget {
  const MonthlyBudgetCard({
    required this.state,
    required this.onSetBudgetTap,
    super.key,
  });

  final FinanceState state;
  final VoidCallback onSetBudgetTap;

  @override
  State<MonthlyBudgetCard> createState() => _MonthlyBudgetCardState();
}

class _MonthlyBudgetCardState extends State<MonthlyBudgetCard> {
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final currencyCode = state.primaryCurrency.code;
    final hasLimit = state.monthlyBudgetLimit > 0;
    final isOverBudget = state.isOverBudget;

    final progressColor = isOverBudget
        ? const Color(0xFFFF7B89)
        : (state.budgetUsageRatio > 0.8
              ? const Color(0xFFFCD34D)
              : const Color(0xFF5EEAD4));

    final displayAmount = CurrencyFormatter.format(
      hasLimit ? state.remainingMonthlyBudget : state.netBalance,
      currencyCode: currencyCode,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.heroTealStart,
            AppColors.heroTealMid,
            AppColors.heroTealEnd,
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.heroTealStart.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: <Widget>[
            // Subtle sweeping fintech arcs in card background
            const Positioned.fill(
              child: CustomPaint(painter: _HeroArcPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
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
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: widget.onSetBudgetTap,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                hasLimit
                                    ? Icons.tune_rounded
                                    : Icons.add_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                hasLimit ? 'Edit Limit' : 'Set Budget',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Large balance + eye privacy toggle
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: FittedBox(
                              key: ValueKey<String>(
                                '${_hideBalance}_${currencyCode}_$displayAmount',
                              ),
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _hideBalance ? '••••••' : displayAmount,
                                maxLines: 1,
                                style: theme.textTheme.displayMedium?.copyWith(
                                  color: isOverBudget
                                      ? const Color(0xFFFFB4BC)
                                      : Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: _hideBalance ? 4 : -0.9,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: _hideBalance ? 'Show balance' : 'Hide balance',
                        onPressed: () =>
                            setState(() => _hideBalance = !_hideBalance),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(36, 36),
                          padding: EdgeInsets.zero,
                        ),
                        icon: Icon(
                          _hideBalance
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  // Spent vs Limit row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          'Spent ${_hideBalance ? '•••' : CurrencyFormatter.format(state.totalExpenses, currencyCode: currencyCode)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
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
                                ? const Color(0xFFFFB4BC)
                                : Colors.white.withValues(alpha: 0.82),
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
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            progressColor,
                          ),
                        );
                      },
                    ),
                  ),
                  if (isOverBudget) ...<Widget>[
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: Color(0xFFFFB4BC),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Exceeded monthly budget by ${CurrencyFormatter.format(state.totalExpenses - state.monthlyBudgetLimit, currencyCode: currencyCode)}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: const Color(0xFFFFB4BC),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppConstants.spacingMd),
                  // Glassmorphic Income / Expenses strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: _HeroFlowStat(
                            label: 'Income',
                            amount: _hideBalance
                                ? '••••'
                                : CurrencyFormatter.formatSigned(
                                    state.totalIncome,
                                    isIncome: true,
                                    currencyCode: currencyCode,
                                  ),
                            icon: Icons.arrow_downward_rounded,
                            badgeColor: const Color(0xFF34D399),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        Expanded(
                          child: _HeroFlowStat(
                            label: 'Expenses',
                            amount: _hideBalance
                                ? '••••'
                                : CurrencyFormatter.formatSigned(
                                    state.totalExpenses,
                                    isIncome: false,
                                    currencyCode: currencyCode,
                                  ),
                            icon: Icons.arrow_upward_rounded,
                            badgeColor: const Color(0xFFFF8A96),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroFlowStat extends StatelessWidget {
  const _HeroFlowStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.badgeColor,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.22),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15, color: badgeColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroArcPainter extends CustomPainter {
  const _HeroArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.08);

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white.withValues(alpha: 0.045);

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      size.width * 0.36,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      size.width * 0.44,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.88),
      size.width * 0.28,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
