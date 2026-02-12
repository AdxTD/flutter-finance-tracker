import 'package:equatable/equatable.dart';

/// Transaction entity representing a financial transaction
class Transaction extends Equatable {
  /// Unique identifier for the transaction
  final String id;

  /// Title/description of the transaction
  final String title;

  /// Transaction amount (positive for income, stored as absolute value)
  final double amount;

  /// Category of the transaction (e.g., Food, Transport, Salary)
  final String category;

  /// Date when the transaction occurred
  final DateTime date;

  /// Whether this is an income (true) or expense (false)
  final bool isIncome;

  /// Optional notes for additional details
  final String? notes;

  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    this.notes,
  });

  @override
  List<Object?> get props => [id, title, amount, category, date, isIncome, notes];
}
