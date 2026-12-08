import 'package:flutter/material.dart';
import 'package:ownwallet/core/constants/app_colors.dart';

/// Metadata for a finance category with icon and subtle pastel accent.
@immutable
class CategoryMeta {
  const CategoryMeta({
    required this.id,
    required this.label,
    required this.icon,
    required this.accent,
    this.isIncome = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final PastelAccent accent;
  final bool isIncome;
}

/// Predefined categories used across Transactions, Subscriptions, and Analytics.
abstract final class AppCategories {
  static const CategoryMeta food = CategoryMeta(
    id: 'food',
    label: 'Food & Dining',
    icon: Icons.restaurant_rounded,
    accent: AppColors.pastelPeach,
  );

  static const CategoryMeta transport = CategoryMeta(
    id: 'transport',
    label: 'Transport',
    icon: Icons.directions_car_rounded,
    accent: AppColors.pastelSky,
  );

  static const CategoryMeta shopping = CategoryMeta(
    id: 'shopping',
    label: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    accent: AppColors.pastelLavender,
  );

  static const CategoryMeta entertainment = CategoryMeta(
    id: 'entertainment',
    label: 'Entertainment',
    icon: Icons.movie_creation_rounded,
    accent: AppColors.pastelRose,
  );

  static const CategoryMeta bills = CategoryMeta(
    id: 'bills',
    label: 'Bills & Utilities',
    icon: Icons.bolt_rounded,
    accent: AppColors.pastelAmber,
  );

  static const CategoryMeta health = CategoryMeta(
    id: 'health',
    label: 'Health & Fitness',
    icon: Icons.favorite_rounded,
    accent: AppColors.pastelMint,
  );

  static const CategoryMeta subscriptions = CategoryMeta(
    id: 'subscriptions',
    label: 'Subscriptions',
    icon: Icons.autorenew_rounded,
    accent: AppColors.pastelIndigo,
  );

  static const CategoryMeta salary = CategoryMeta(
    id: 'salary',
    label: 'Salary',
    icon: Icons.account_balance_wallet_rounded,
    accent: AppColors.pastelSage,
    isIncome: true,
  );

  static const CategoryMeta freelance = CategoryMeta(
    id: 'freelance',
    label: 'Freelance',
    icon: Icons.work_rounded,
    accent: AppColors.pastelTeal,
    isIncome: true,
  );

  static const CategoryMeta other = CategoryMeta(
    id: 'other',
    label: 'Other',
    icon: Icons.category_rounded,
    accent: AppColors.pastelSlate,
  );

  static const List<CategoryMeta> all = <CategoryMeta>[
    food,
    transport,
    shopping,
    entertainment,
    bills,
    health,
    subscriptions,
    salary,
    freelance,
    other,
  ];

  static List<CategoryMeta> get expenseCategories =>
      all.where((c) => !c.isIncome).toList(growable: false);

  static List<CategoryMeta> get incomeCategories =>
      all.where((c) => c.isIncome).toList(growable: false);

  static CategoryMeta byId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => other,
    );
  }
}
