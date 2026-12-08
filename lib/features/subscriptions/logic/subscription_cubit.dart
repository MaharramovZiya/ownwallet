import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ownwallet/core/models/finance_enums.dart';
import 'package:ownwallet/core/settings/settings_cubit.dart';
import 'package:ownwallet/core/settings/settings_state.dart';
import 'package:ownwallet/core/storage/local_storage_service.dart';
import 'package:ownwallet/features/subscriptions/data/models/subscription_model.dart';
import 'package:ownwallet/features/subscriptions/logic/subscription_state.dart';
import 'package:ownwallet/features/transactions/data/models/transaction_model.dart';
import 'package:ownwallet/features/transactions/logic/finance_cubit.dart';

/// Manages active/paused subscriptions, monthly recurring cost, upcoming
/// renewals (within 3 days), and auto-syncing paid renewals into [FinanceCubit].
class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit({
    required this._financeCubit,
    required SettingsCubit settingsCubit,
    LocalStorageService? storageService,
    DateTime Function()? nowProvider,
  }) : _settingsCubit = settingsCubit,
       _storageService = storageService,
       _nowProvider = nowProvider ?? DateTime.now,
       super(
         _computeState(
           subscriptions:
               storageService?.getSubscriptions() ??
               const <SubscriptionModel>[],
           settings: settingsCubit.state,
           now: (nowProvider ?? DateTime.now)(),
         ),
       ) {
    _lastSettings = settingsCubit.state;
    _settingsSub = _settingsCubit.stream.listen((settings) {
      final prev = _lastSettings;
      _lastSettings = settings;
      if (prev.primaryCurrency != settings.primaryCurrency ||
          prev.exchangeRates != settings.exchangeRates) {
        _recompute(settings: settings);
      }
    });
  }

  static const int upcomingRenewalWindowDays = 3;
  static const int dashboardRenewalWindowDays = 7;

  final FinanceCubit _financeCubit;
  final SettingsCubit _settingsCubit;
  final LocalStorageService? _storageService;
  final DateTime Function() _nowProvider;
  late SettingsState _lastSettings;
  late final StreamSubscription<SettingsState> _settingsSub;

  void loadSubscriptions() {
    final items =
        _storageService?.getSubscriptions() ?? state.subscriptions.toList();
    _recompute(subscriptions: items);
  }

  Future<void> addSubscription(SubscriptionModel subscription) async {
    await _storageService?.saveSubscription(subscription);
    final updated = <SubscriptionModel>[
      ...state.subscriptions.where((s) => s.id != subscription.id),
      subscription,
    ]..sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));
    _recompute(subscriptions: updated);
  }

  Future<void> updateSubscription(SubscriptionModel subscription) async {
    await addSubscription(subscription);
  }

  Future<void> toggleSubscriptionStatus(String id) async {
    final index = state.subscriptions.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final current = state.subscriptions[index];
    await addSubscription(current.copyWith(isActive: !current.isActive));
  }

  Future<void> deleteSubscription(String id) async {
    await _storageService?.deleteSubscription(id);
    final updated = state.subscriptions
        .where((s) => s.id != id)
        .toList(growable: false);
    _recompute(subscriptions: updated);
  }

  /// Records a renewal payment by automatically creating a new expense in
  /// [FinanceCubit] and advancing [sub.nextBillingDate] by one billing cycle.
  Future<TransactionModel> markSubscriptionAsPaid(
    SubscriptionModel sub, {
    DateTime? paidAt,
  }) async {
    final paymentDate = paidAt ?? _nowProvider();
    final expense = TransactionModel(
      id: 'sub_${sub.id}_${paymentDate.microsecondsSinceEpoch}',
      title: sub.serviceName,
      amount: sub.amount,
      currency: sub.currency,
      category: sub.category,
      date: paymentDate,
      isExpense: true,
      notes: 'Subscription renewal (${sub.billingCycle.label})',
    );

    await _financeCubit.addTransaction(expense);

    final nextDate = advanceBillingDate(sub.nextBillingDate, sub.billingCycle);
    final updatedSub = sub.copyWith(nextBillingDate: nextDate);
    await addSubscription(updatedSub);

    return expense;
  }

  /// Advances [date] by 1 month or 1 year, clamping end-of-month days cleanly
  /// (e.g. Jan 31 -> Feb 28/29, Feb 29 -> Feb 28).
  static DateTime advanceBillingDate(DateTime date, BillingCycle cycle) {
    final targetYear = cycle == BillingCycle.yearly
        ? date.year + 1
        : (date.month == 12 ? date.year + 1 : date.year);
    final targetMonth = cycle == BillingCycle.yearly
        ? date.month
        : (date.month == 12 ? 1 : date.month + 1);
    final maxDay = _daysInMonth(targetYear, targetMonth);
    final clampedDay = date.day > maxDay ? maxDay : date.day;

    return DateTime(
      targetYear,
      targetMonth,
      clampedDay,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
  }

  static int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  void _recompute({
    List<SubscriptionModel>? subscriptions,
    SettingsState? settings,
  }) {
    emit(
      _computeState(
        subscriptions: subscriptions ?? state.subscriptions,
        settings: settings ?? _settingsCubit.state,
        now: _nowProvider(),
      ),
    );
  }

  static SubscriptionState _computeState({
    required List<SubscriptionModel> subscriptions,
    required SettingsState settings,
    required DateTime now,
  }) {
    final sorted = List<SubscriptionModel>.from(subscriptions)
      ..sort((a, b) => a.nextBillingDate.compareTo(b.nextBillingDate));

    final today = DateTime(now.year, now.month, now.day);
    double monthlyTotal = 0.0;
    final upcoming3Days = <SubscriptionModel>[];
    final upcoming7Days = <SubscriptionModel>[];

    for (final sub in sorted) {
      if (!sub.isActive) continue;

      monthlyTotal += settings.convertToPrimary(
        sub.monthlyEquivalentAmount,
        sub.currency,
      );

      final billingDay = DateTime(
        sub.nextBillingDate.year,
        sub.nextBillingDate.month,
        sub.nextBillingDate.day,
      );
      final diffDays = billingDay.difference(today).inDays;
      if (diffDays >= 0 && diffDays <= upcomingRenewalWindowDays) {
        upcoming3Days.add(sub);
      }
      if (diffDays >= 0 && diffDays <= dashboardRenewalWindowDays) {
        upcoming7Days.add(sub);
      }
    }

    return SubscriptionState(
      subscriptions: sorted,
      upcomingRenewals: upcoming3Days,
      upcomingRenewalsNext7Days: upcoming7Days,
      totalMonthlyRecurringCost: monthlyTotal,
      primaryCurrency: settings.primaryCurrency,
    );
  }

  @override
  Future<void> close() async {
    await _settingsSub.cancel();
    return super.close();
  }
}
