import 'package:flutter/material.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/theme/app_theme_extension.dart';
import 'package:ownwallet/core/utils/color_utils.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';

/// Clean card displaying a subscription's avatar, billing cycle badge,
/// countdown until next payment (highlighted when <= 3 days), and pause/resume toggle.
class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({
    required this.subscription,
    required this.onTap,
    required this.onToggleActive,
    required this.onDelete,
    required this.onPayNow,
    super.key,
  });

  final SubscriptionModel subscription;
  final VoidCallback onTap;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;
  final VoidCallback onPayNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownTheme = context.ownTheme;
    final accentColor = ColorUtils.fromHex(
      subscription.colorHex,
      fallback: theme.colorScheme.primary,
    );

    final daysLeft = AppDateUtils.daysUntil(subscription.nextBillingDate);
    final isDueSoon = subscription.isActive && daysLeft <= 3;

    final statusText = !subscription.isActive
        ? 'Paused'
        : daysLeft < 0
        ? 'Overdue by ${daysLeft.abs()}d'
        : daysLeft == 0
        ? 'Due today'
        : daysLeft == 1
        ? '1 day left'
        : '$daysLeft days left';

    return Dismissible(
      key: ValueKey<String>(subscription.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: ownTheme.expenseColor,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: subscription.isActive ? 1.0 : 0.62,
        child: OwnWalletCard(
          onTap: onTap,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  // Service Avatar
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        subscription.serviceName.isNotEmpty
                            ? subscription.serviceName[0].toUpperCase()
                            : 'S',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Name + Cycle Badge + Countdown
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          subscription.serviceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                subscription.billingCycle.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDueSoon
                                    ? ownTheme.warningSoftColor
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (isDueSoon) ...<Widget>[
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 12,
                                      color: ownTheme.warningColor,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Flexible(
                                    child: Text(
                                      statusText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: isDueSoon
                                                ? ownTheme.warningColor
                                                : theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Amount + Toggle Switch
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        CurrencyFormatter.format(
                          subscription.amount,
                          currencyCode: subscription.currency.code,
                        ),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subscription.billingCycle == BillingCycle.yearly)
                        Text(
                          '${CurrencyFormatter.format(subscription.monthlyEquivalentAmount, currencyCode: subscription.currency.code)}/mo',
                          style: theme.textTheme.labelSmall,
                        ),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 28,
                        child: Switch.adaptive(
                          value: subscription.isActive,
                          onChanged: (_) => onToggleActive(),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (isDueSoon) ...<Widget>[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Renews ${AppDateUtils.formatShortDate(subscription.nextBillingDate)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: onPayNow,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(88, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Pay Now'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
