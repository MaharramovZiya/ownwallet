import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Represents a recurring subscription tracked in OwnWallet.
class SubscriptionModel extends Equatable {
  const SubscriptionModel({
    required this.id,
    required this.serviceName,
    required this.amount,
    required this.currency,
    required this.billingCycle,
    required this.nextBillingDate,
    this.category = TransactionCategory.subscription,
    this.colorHex = '#4F46E5',
    this.isActive = true,
    this.reminderDaysBefore = 3,
  });

  final String id;
  final String serviceName;
  final double amount;
  final AppCurrency currency;
  final BillingCycle billingCycle;
  final DateTime nextBillingDate;
  final TransactionCategory category;
  final String colorHex;
  final bool isActive;
  final int reminderDaysBefore;

  /// Normalized monthly cost (yearly subscriptions divided by 12).
  double get monthlyEquivalentAmount =>
      billingCycle == BillingCycle.yearly ? amount / 12.0 : amount;

  /// Normalized yearly cost (monthly subscriptions multiplied by 12).
  double get yearlyEquivalentAmount =>
      billingCycle == BillingCycle.monthly ? amount * 12.0 : amount;

  SubscriptionModel copyWith({
    String? id,
    String? serviceName,
    double? amount,
    AppCurrency? currency,
    BillingCycle? billingCycle,
    DateTime? nextBillingDate,
    TransactionCategory? category,
    String? colorHex,
    bool? isActive,
    int? reminderDaysBefore,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      category: category ?? this.category,
      colorHex: colorHex ?? this.colorHex,
      isActive: isActive ?? this.isActive,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    serviceName,
    amount,
    currency,
    billingCycle,
    nextBillingDate,
    category,
    colorHex,
    isActive,
    reminderDaysBefore,
  ];
}

/// Manual Hive binary adapter for [SubscriptionModel].
class SubscriptionModelAdapter extends TypeAdapter<SubscriptionModel> {
  @override
  final int typeId = HiveTypeIds.subscriptionModel;

  @override
  SubscriptionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final rawNextBillingDate = fields[5];
    final nextBillingDate = rawNextBillingDate is int
        ? DateTime.fromMicrosecondsSinceEpoch(rawNextBillingDate)
        : rawNextBillingDate as DateTime;
    return SubscriptionModel(
      id: fields[0] as String,
      serviceName: fields[1] as String,
      amount: (fields[2] as num).toDouble(),
      currency: fields[3] as AppCurrency,
      billingCycle: fields[4] as BillingCycle,
      nextBillingDate: nextBillingDate,
      category: fields[6] as TransactionCategory,
      colorHex: fields[7] as String,
      isActive: fields[8] as bool,
      reminderDaysBefore: fields[9] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SubscriptionModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.serviceName)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.billingCycle)
      ..writeByte(5)
      ..write(obj.nextBillingDate.microsecondsSinceEpoch)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.colorHex)
      ..writeByte(8)
      ..write(obj.isActive)
      ..writeByte(9)
      ..write(obj.reminderDaysBefore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
