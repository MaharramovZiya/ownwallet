import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';

/// Financial analytics & export feature entry page.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        OwnWalletCard(
          elevated: true,
          child: Column(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.pastelTeal.background(brightness),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.pie_chart_rounded,
                  size: 28,
                  color: AppColors.pastelTeal.foreground(brightness),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Spending Insights & Reports',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Interactive charts and CSV / PDF exports will live here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
