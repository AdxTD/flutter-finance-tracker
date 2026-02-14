import 'package:finance_tracker/domain/entities/create_transaction_params.dart';

/// Transaction entity representing a financial transaction
class Transaction extends CreateTransactionParams {
  /// Unique identifier for the transaction
  final String id;

  const Transaction({
    required this.id,
    required super.title,
    required super.amount,
    required super.category,
    required super.date,
    required super.isIncome,
    super.notes,
  });

  Transaction copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    bool? isIncome,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, title, amount, category, date, isIncome, notes];
}
