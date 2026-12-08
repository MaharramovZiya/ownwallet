import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';

/// Signature dark obsidian-emerald summary card displaying
/// 'Total Monthly Recurring Spend' and 'Yearly Projection'.
class SubscriptionSummaryCard extends StatelessWidget {
  const SubscriptionSummaryCard({required this.state, super.key});

  final SubscriptionState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyCode = state.primaryCurrency.code;
    final activeCount = state.activeSubscriptions.length;
    final pausedCount = state.pausedSubscriptions.length;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.heroObsidianStart,
            AppColors.heroObsidianEnd,
            AppColors.heroTealStart,
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.heroObsidianStart.withValues(alpha: 0.28),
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
            const Positioned.fill(
              child: CustomPaint(painter: _SubCardArcPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.autorenew_rounded,
                          color: Color(0xFF5EEAD4),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Total Monthly Recurring Spend',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: FittedBox(
                      key: ValueKey<String>(
                        '${currencyCode}_${state.totalMonthlyRecurringCost}',
                      ),
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.format(
                          state.totalMonthlyRecurringCost,
                          currencyCode: currencyCode,
                        ),
                        maxLines: 1,
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Yearly Projection',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  CurrencyFormatter.format(
                                    state.totalYearlyRecurringCost,
                                    currencyCode: currencyCode,
                                  ),
                                  maxLines: 1,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5EEAD4).withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              pausedCount > 0
                                  ? '$activeCount active • $pausedCount paused'
                                  : '$activeCount active',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF5EEAD4),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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

class _SubCardArcPainter extends CustomPainter {
  const _SubCardArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.07);

    final glowPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF2DD4BF).withValues(alpha: 0.06);

    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.18),
      size.width * 0.34,
      glowPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.18),
      size.width * 0.44,
      strokePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
