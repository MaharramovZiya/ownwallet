import 'package:equatable/equatable.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';

/// Immutable state managed by [SubscriptionCubit].
class SubscriptionState extends Equatable {
  SubscriptionState({
    required List<SubscriptionModel> subscriptions,
    required List<SubscriptionModel> upcomingRenewals,
    List<SubscriptionModel> upcomingRenewalsNext7Days =
        const <SubscriptionModel>[],
    this.totalMonthlyRecurringCost = 0.0,
    this.primaryCurrency = AppCurrency.usd,
  }) : subscriptions = List<SubscriptionModel>.unmodifiable(subscriptions),
       upcomingRenewals = List<SubscriptionModel>.unmodifiable(
         upcomingRenewals,
       ),
       upcomingRenewalsNext7Days = List<SubscriptionModel>.unmodifiable(
         upcomingRenewalsNext7Days,
       );

  final List<SubscriptionModel> subscriptions;

  /// Active subscriptions renewing within the next 3 days (inclusive).
  final List<SubscriptionModel> upcomingRenewals;

  /// Active subscriptions renewing within the next 7 days (inclusive).
  final List<SubscriptionModel> upcomingRenewalsNext7Days;

  /// Sum of active subscriptions' monthly-equivalent cost in [primaryCurrency].
  final double totalMonthlyRecurringCost;

  final AppCurrency primaryCurrency;

  List<SubscriptionModel> get activeSubscriptions =>
      subscriptions.where((s) => s.isActive).toList(growable: false);

  List<SubscriptionModel> get pausedSubscriptions =>
      subscriptions.where((s) => !s.isActive).toList(growable: false);

  double get totalYearlyRecurringCost => totalMonthlyRecurringCost * 12.0;

  @override
  List<Object?> get props => <Object?>[
    subscriptions,
    upcomingRenewals,
    upcomingRenewalsNext7Days,
    totalMonthlyRecurringCost,
    primaryCurrency,
  ];
}
