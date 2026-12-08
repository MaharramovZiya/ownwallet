import 'package:flutter/material.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Visual preset template for 1-tap subscription entry in the presentation layer.
@immutable
class SubscriptionTemplate {
  const SubscriptionTemplate({
    required this.serviceName,
    required this.defaultAmount,
    required this.billingCycle,
    required this.category,
    required this.colorHex,
    required this.icon,
  });

  final String serviceName;
  final double defaultAmount;
  final BillingCycle billingCycle;
  final TransactionCategory category;
  final String colorHex;
  final IconData icon;
}

/// Popular preset subscription templates for fast 1-tap entry.
abstract final class SubscriptionTemplates {
  static const List<SubscriptionTemplate> popular = <SubscriptionTemplate>[
    SubscriptionTemplate(
      serviceName: 'Netflix',
      defaultAmount: 15.49,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.entertainment,
      colorHex: '#E50914',
      icon: Icons.movie_rounded,
    ),
    SubscriptionTemplate(
      serviceName: 'Spotify',
      defaultAmount: 10.99,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.entertainment,
      colorHex: '#1DB954',
      icon: Icons.music_note_rounded,
    ),
    SubscriptionTemplate(
      serviceName: 'iCloud',
      defaultAmount: 2.99,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.subscription,
      colorHex: '#007AFF',
      icon: Icons.cloud_rounded,
    ),
    SubscriptionTemplate(
      serviceName: 'YouTube Premium',
      defaultAmount: 13.99,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.entertainment,
      colorHex: '#FF0000',
      icon: Icons.play_circle_filled_rounded,
    ),
    SubscriptionTemplate(
      serviceName: 'ChatGPT',
      defaultAmount: 20.00,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.subscription,
      colorHex: '#10A37F',
      icon: Icons.auto_awesome_rounded,
    ),
    SubscriptionTemplate(
      serviceName: 'Gym',
      defaultAmount: 39.00,
      billingCycle: BillingCycle.monthly,
      category: TransactionCategory.other,
      colorHex: '#F97316',
      icon: Icons.fitness_center_rounded,
    ),
  ];

  static const List<String> colorSwatches = <String>[
    '#4F46E5',
    '#E50914',
    '#1DB954',
    '#007AFF',
    '#10A37F',
    '#F97316',
    '#9333EA',
    '#EC4899',
  ];
}
