import 'package:hive/hive.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';

part 'transaction_model.g.dart';

/// Hive data model for Transaction entity
@HiveType(typeId: 0)
class TransactionModel extends Transaction {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String title;

  @HiveField(2)
  @override
  final double amount;

  @HiveField(3)
  @override
  final String category;

  @HiveField(4)
  @override
  final DateTime date;

  @HiveField(5)
  @override
  final bool isIncome;

  @HiveField(6)
  @override
  final String? notes;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    this.notes,
  }) : super(
          id: id,
          title: title,
          amount: amount,
          category: category,
          date: date,
          isIncome: isIncome,
          notes: notes,
        );

  /// Create a TransactionModel from a Transaction entity
  factory TransactionModel.fromEntity(Transaction transaction) {
    return TransactionModel(
      id: transaction.id,
      title: transaction.title,
      amount: transaction.amount,
      category: transaction.category,
      date: transaction.date,
      isIncome: transaction.isIncome,
      notes: transaction.notes,
    );
  }

  /// Convert this model to a Transaction entity
  Transaction toEntity() {
    return Transaction(
      id: id,
      title: title,
      amount: amount,
      category: category,
      date: date,
      isIncome: isIncome,
      notes: notes,
    );
  }
}
