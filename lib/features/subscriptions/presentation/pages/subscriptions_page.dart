import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/constants/app_constants.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/widgets/own_wallet_card.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_cubit.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';
import 'package:ownwallet/features/subscriptions/presentation/widgets/add_edit_subscription_sheet.dart';
import 'package:ownwallet/features/subscriptions/presentation/widgets/subscription_card.dart';
import 'package:ownwallet/features/subscriptions/presentation/widgets/subscription_summary_card.dart';

/// Subscriptions tracker screen with monthly/yearly projection header,
/// active & paused subscription cards, and 1-tap template bottom sheet.
class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  void _openEditSheet(BuildContext context, SubscriptionModel? existing) {
    final primaryCurrency = context.read<SettingsCubit>().state.primaryCurrency;
    final cubit = context.read<SubscriptionCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddEditSubscriptionSheet(
        initialCurrency: primaryCurrency,
        existingSubscription: existing,
        onSubmit: (model) => existing != null
            ? cubit.updateSubscription(model)
            : cubit.addSubscription(model),
      ),
    );
  }

  Future<void> _handleDelete(
    BuildContext context,
    SubscriptionModel sub,
  ) async {
    final cubit = context.read<SubscriptionCubit>();
    await cubit.deleteSubscription(sub.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${sub.serviceName}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.addSubscription(sub),
          ),
        ),
      );
  }

  Future<void> _handlePayNow(
    BuildContext context,
    SubscriptionModel sub,
  ) async {
    await context.read<SubscriptionCubit>().markSubscriptionAsPaid(sub);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Paid ${sub.serviceName} & synced expense to Wallet'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;

    return BlocBuilder<SubscriptionCubit, SubscriptionState>(
      builder: (context, state) {
        final active = state.activeSubscriptions;
        final paused = state.pausedSubscriptions;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
          children: <Widget>[
            SubscriptionSummaryCard(state: state),
            const SizedBox(height: AppConstants.spacingLg),
            if (state.subscriptions.isEmpty)
              OwnWalletCard(
                child: Column(
                  children: <Widget>[
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.pastelIndigo.background(brightness),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.subscriptions_rounded,
                        size: 26,
                        color: AppColors.pastelIndigo.foreground(brightness),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'No subscriptions yet',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Track Netflix, Spotify, iCloud, and more with 1-tap templates.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _openEditSheet(context, null),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Subscription'),
                    ),
                  ],
                ),
              )
            else ...<Widget>[
              if (active.isNotEmpty) ...<Widget>[
                Text(
                  'Active (${active.length})',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final sub in active) ...<Widget>[
                  SubscriptionCard(
                    subscription: sub,
                    onTap: () => _openEditSheet(context, sub),
                    onToggleActive: () => context
                        .read<SubscriptionCubit>()
                        .toggleSubscriptionStatus(sub.id),
                    onDelete: () => _handleDelete(context, sub),
                    onPayNow: () => _handlePayNow(context, sub),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
              if (paused.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Paused (${paused.length})',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                for (final sub in paused) ...<Widget>[
                  SubscriptionCard(
                    subscription: sub,
                    onTap: () => _openEditSheet(context, sub),
                    onToggleActive: () => context
                        .read<SubscriptionCubit>()
                        .toggleSubscriptionStatus(sub.id),
                    onDelete: () => _handleDelete(context, sub),
                    onPayNow: () => _handlePayNow(context, sub),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ],
        );
      },
    );
  }
}
