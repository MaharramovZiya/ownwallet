import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/utils/currency_formatter.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';

/// Subscriptions tracker feature entry page.
class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            OwnWalletCard(
              elevated: true,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.pastelIndigo.background(brightness),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.autorenew_rounded,
                      color: AppColors.pastelIndigo.foreground(brightness),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Monthly Recurring',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyFormatter.format(
                            state.totalMonthlyRecurringCost,
                            currencyCode: state.primaryCurrency.code,
                          ),
                          style: theme.textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OwnWalletCard(
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.subscriptions_rounded,
                    size: 36,
                    color: AppColors.pastelIndigo.foreground(brightness),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No active subscriptions',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Track streaming, cloud, and SaaS renewals in one place.',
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
