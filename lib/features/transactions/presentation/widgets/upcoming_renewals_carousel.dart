import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/utils/date_utils.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';

/// Horizontal scrollable carousel of subscriptions due in the next 7 days
/// with a 1-tap 'Pay Now' action button.
class UpcomingRenewalsCarousel extends StatelessWidget {
  const UpcomingRenewalsCarousel({
    required this.renewals,
    required this.onPayNow,
    super.key,
  });

  final List<SubscriptionModel> renewals;
  final ValueChanged<SubscriptionModel> onPayNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Upcoming Renewals',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.pastelIndigo.background(brightness),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                renewals.isEmpty ? 'Next 7 days' : '${renewals.length} due',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.pastelIndigo.foreground(brightness),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (renewals.isEmpty)
          OwnWalletCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.pastelMint.background(brightness),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.pastelMint.foreground(brightness),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('All clear', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'No subscriptions due in the next 7 days.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 176,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: renewals.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final sub = renewals[index];
                return _RenewalCard(
                  subscription: sub,
                  onPayNow: () => onPayNow(sub),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _RenewalCard extends StatelessWidget {
  const _RenewalCard({required this.subscription, required this.onPayNow});

  final SubscriptionModel subscription;
  final VoidCallback onPayNow;

  Color _parseColor(String hex, Color fallback) {
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  String _dueLabel(DateTime nextDate) {
    final days = AppDateUtils.daysUntil(nextDate);
    if (days <= 0) return 'Due today';
    if (days == 1) return 'Due tomorrow';
    return 'In $days days';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = _parseColor(
      subscription.colorHex,
      theme.colorScheme.primary,
    );

    return SizedBox(
      width: 196,
      child: OwnWalletCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Center(
                    child: Text(
                      subscription.serviceName.isNotEmpty
                          ? subscription.serviceName[0].toUpperCase()
                          : 'S',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        subscription.serviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        _dueLabel(subscription.nextBillingDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                CurrencyFormatter.format(
                  subscription.amount,
                  currencyCode: subscription.currency.code,
                ),
                maxLines: 1,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 36,
              child: FilledButton.tonal(
                onPressed: onPayNow,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(double.infinity, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Pay Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
