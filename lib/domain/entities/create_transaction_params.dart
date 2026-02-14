import 'package:equatable/equatable.dart';

class CreateTransactionParams extends Equatable {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
  final String? notes;

  const CreateTransactionParams({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    this.notes,
  });

  @override
  List<Object?> get props => [title, amount, category, date, isIncome, notes];
}
