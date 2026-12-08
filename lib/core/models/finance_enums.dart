import 'package:hive_flutter/hive_flutter.dart';

/// Centralized Hive type IDs to prevent adapter collisions.
abstract final class HiveTypeIds {
  static const int appCurrency = 0;
  static const int transactionCategory = 1;
  static const int billingCycle = 2;
  static const int transactionModel = 3;
  static const int subscriptionModel = 4;
}

/// Supported currencies in OwnWallet.
enum AppCurrency {
  azn('AZN', '₼', 'Azerbaijani Manat'),
  usd('USD', '\$', 'US Dollar'),
  eur('EUR', '€', 'Euro');

  const AppCurrency(this.code, this.symbol, this.displayName);

  final String code;
  final String symbol;
  final String displayName;

  static AppCurrency? tryFromCode(String? code) {
    final normalized = code?.trim().toUpperCase();
    for (final currency in AppCurrency.values) {
      if (currency.code == normalized) return currency;
    }
    return null;
  }

  static AppCurrency fromCode(String? code) =>
      tryFromCode(code) ?? AppCurrency.usd;
}

class AppCurrencyAdapter extends TypeAdapter<AppCurrency> {
  @override
  final int typeId = HiveTypeIds.appCurrency;

  @override
  AppCurrency read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= 0 && index < AppCurrency.values.length) {
      return AppCurrency.values[index];
    }
    return AppCurrency.usd;
  }

  @override
  void write(BinaryWriter writer, AppCurrency obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppCurrencyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

/// Categories shared across transactions, subscriptions, and analytics.
enum TransactionCategory {
  food('food', 'Food'),
  transport('transport', 'Transport'),
  shopping('shopping', 'Shopping'),
  bills('bills', 'Bills'),
  entertainment('entertainment', 'Entertainment'),
  subscription('subscription', 'Subscription'),
  other('other', 'Other');

  const TransactionCategory(this.id, this.label);

  final String id;
  final String label;

  static TransactionCategory fromId(String? id) {
    final normalized = id?.trim().toLowerCase();
    return TransactionCategory.values.firstWhere(
      (c) => c.id == normalized,
      orElse: () => TransactionCategory.other,
    );
  }
}

class TransactionCategoryAdapter extends TypeAdapter<TransactionCategory> {
  @override
  final int typeId = HiveTypeIds.transactionCategory;

  @override
  TransactionCategory read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= 0 && index < TransactionCategory.values.length) {
      return TransactionCategory.values[index];
    }
    return TransactionCategory.other;
  }

  @override
  void write(BinaryWriter writer, TransactionCategory obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

/// Recurring billing intervals for subscriptions.
enum BillingCycle {
  monthly('Monthly'),
  yearly('Yearly');

  const BillingCycle(this.label);

  final String label;
}

class BillingCycleAdapter extends TypeAdapter<BillingCycle> {
  @override
  final int typeId = HiveTypeIds.billingCycle;

  @override
  BillingCycle read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= 0 && index < BillingCycle.values.length) {
      return BillingCycle.values[index];
    }
    return BillingCycle.monthly;
  }

  @override
  void write(BinaryWriter writer, BillingCycle obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BillingCycleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
