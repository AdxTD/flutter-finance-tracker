import 'package:equatable/equatable.dart';
import 'package:finance_tracker/domain/entities/create_transaction_params.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger loading of transactions
class LoadTransactions extends TransactionEvent {
  const LoadTransactions();
}

/// Event to add a new transaction
class AddTransaction extends TransactionEvent {
  final CreateTransactionParams params;

  const AddTransaction(this.params);

  @override
  List<Object?> get props => [params];
}

/// Event to filter transactions by type
class FilterTransactions extends TransactionEvent {
  final TransactionFilter filter;

  const FilterTransactions(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Filter types for transactions
enum TransactionFilter { all, income, expense }

/// Event to update an existing transaction
class UpdateTransaction extends TransactionEvent {
  final Transaction transaction;

  const UpdateTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

/// Event to delete a transaction
class DeleteTransaction extends TransactionEvent {
  final String id;

  const DeleteTransaction(this.id);

  @override
  List<Object?> get props => [id];
}

/// Event to filter transactions by date range
class FilterByDateRange extends TransactionEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const FilterByDateRange({this.startDate, this.endDate});

  @override
  List<Object?> get props => [startDate, endDate];
}
