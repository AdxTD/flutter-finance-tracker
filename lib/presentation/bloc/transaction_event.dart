import 'package:equatable/equatable.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger loading of transactions
class LoadTransactions extends TransactionEvent {}

/// Event to add a new transaction
class AddTransaction extends TransactionEvent {
  final Transaction transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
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
