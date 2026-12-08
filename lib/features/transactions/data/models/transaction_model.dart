import 'package:equatable/equatable.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ownwallet/core/models/finance_enums.dart';

/// Represents a single income or expense transaction stored in Hive.
class TransactionModel extends Equatable {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    this.isExpense = true,
    this.notes,
  });

  final String id;
  final String title;
  final double amount;
  final AppCurrency currency;
  final TransactionCategory category;
  final DateTime date;
  final bool isExpense;
  final String? notes;

  bool get isIncome => !isExpense;

  TransactionModel copyWith({
    String? id,
    String? title,
    double? amount,
    AppCurrency? currency,
    TransactionCategory? category,
    DateTime? date,
    bool? isExpense,
    String? notes,
    bool clearNotes = false,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      date: date ?? this.date,
      isExpense: isExpense ?? this.isExpense,
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    amount,
    currency,
    category,
    date,
    isExpense,
    notes,
  ];
}

/// Manual Hive binary adapter for [TransactionModel].
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = HiveTypeIds.transactionModel;

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final rawDate = fields[5];
    final date = rawDate is int
        ? DateTime.fromMicrosecondsSinceEpoch(rawDate)
        : rawDate as DateTime;
    return TransactionModel(
      id: fields[0] as String,
      title: fields[1] as String,
      amount: (fields[2] as num).toDouble(),
      currency: fields[3] as AppCurrency,
      category: fields[4] as TransactionCategory,
      date: date,
      isExpense: fields[6] as bool,
      notes: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.date.microsecondsSinceEpoch)
      ..writeByte(6)
      ..write(obj.isExpense)
      ..writeByte(7)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
