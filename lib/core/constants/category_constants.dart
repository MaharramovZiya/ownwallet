import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Visual metadata for a [TransactionCategory] with icon and pastel accent.
@immutable
class CategoryMeta {
  const CategoryMeta({
    required this.category,
    required this.label,
    required this.icon,
    required this.accent,
  });

  final TransactionCategory category;
  final String label;
  final IconData icon;
  final PastelAccent accent;

  String get id => category.id;
}

/// Predefined category visuals used across Transactions, Subscriptions, and Analytics.
abstract final class AppCategories {
  static const CategoryMeta food = CategoryMeta(
    category: TransactionCategory.food,
    label: 'Food',
    icon: Icons.restaurant_rounded,
    accent: AppColors.pastelPeach,
  );

  static const CategoryMeta transport = CategoryMeta(
    category: TransactionCategory.transport,
    label: 'Transport',
    icon: Icons.directions_car_rounded,
    accent: AppColors.pastelSky,
  );

  static const CategoryMeta shopping = CategoryMeta(
    category: TransactionCategory.shopping,
    label: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    accent: AppColors.pastelLavender,
  );

  static const CategoryMeta bills = CategoryMeta(
    category: TransactionCategory.bills,
    label: 'Bills',
    icon: Icons.bolt_rounded,
    accent: AppColors.pastelAmber,
  );

  static const CategoryMeta entertainment = CategoryMeta(
    category: TransactionCategory.entertainment,
    label: 'Entertainment',
    icon: Icons.movie_creation_rounded,
    accent: AppColors.pastelRose,
  );

  static const CategoryMeta subscription = CategoryMeta(
    category: TransactionCategory.subscription,
    label: 'Subscription',
    icon: Icons.autorenew_rounded,
    accent: AppColors.pastelIndigo,
  );

  static const CategoryMeta other = CategoryMeta(
    category: TransactionCategory.other,
    label: 'Other',
    icon: Icons.category_rounded,
    accent: AppColors.pastelSlate,
  );

  static const List<CategoryMeta> all = <CategoryMeta>[
    food,
    transport,
    shopping,
    bills,
    entertainment,
    subscription,
    other,
  ];

  static CategoryMeta forCategory(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.food => food,
      TransactionCategory.transport => transport,
      TransactionCategory.shopping => shopping,
      TransactionCategory.bills => bills,
      TransactionCategory.entertainment => entertainment,
      TransactionCategory.subscription => subscription,
      TransactionCategory.other => other,
    };
  }

  static CategoryMeta byId(String id) =>
      forCategory(TransactionCategory.fromId(id));
}
