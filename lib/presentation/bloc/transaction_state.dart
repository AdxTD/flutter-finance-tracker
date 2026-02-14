import 'package:equatable/equatable.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';

enum TransactionStatus { initial, loading, success, failure }

class TransactionState extends Equatable {
  final TransactionStatus status;
  final List<Transaction> allTransactions;
  final List<Transaction> filteredTransactions;
  final double totalBalance;
  final TransactionFilter currentFilter;
  final String? errorMessage;

  const TransactionState({
    this.status = TransactionStatus.initial,
    this.allTransactions = const [],
    this.filteredTransactions = const [],
    this.totalBalance = 0.0,
    this.currentFilter = TransactionFilter.all,
    this.errorMessage,
  });

  TransactionState copyWith({
    TransactionStatus? status,
    List<Transaction>? allTransactions,
    List<Transaction>? filteredTransactions,
    double? totalBalance,
    TransactionFilter? currentFilter,
    String? errorMessage,
  }) {
    return TransactionState(
      status: status ?? this.status,
      allTransactions: allTransactions ?? this.allTransactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      totalBalance: totalBalance ?? this.totalBalance,
      currentFilter: currentFilter ?? this.currentFilter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allTransactions,
        filteredTransactions,
        totalBalance,
        currentFilter,
        errorMessage,
      ];
}
