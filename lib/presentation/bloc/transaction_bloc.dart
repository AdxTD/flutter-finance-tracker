import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:finance_tracker/domain/repositories/transaction_repository.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/bloc/transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository _repository;

  TransactionBloc(this._repository) : super(const TransactionState()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<FilterTransactions>(_onFilterTransactions);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<FilterByDateRange>(_onFilterByDateRange);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(state.copyWith(status: TransactionStatus.loading));

    final result = await _repository.getTransactions();

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (transactions) {
        // Sort transactions by date (newest first)
        transactions.sort((a, b) => b.date.compareTo(a.date));
        
        final totalBalance = _calculateBalance(transactions);
        
        emit(state.copyWith(
          status: TransactionStatus.success,
          allTransactions: transactions,
          filteredTransactions: _applyFilter(
            transactions,
            state.currentFilter,
            state.startDate,
            state.endDate,
          ),
          totalBalance: totalBalance,
        ));
      },
    );
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    // We don't set loading here to keep UI responsive
    
    final result = await _repository.addTransaction(event.params);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (newTransaction) {
        // Optimistic update: create new list with added transaction
        final updatedTransactions = List<Transaction>.from(state.allTransactions)
          ..add(newTransaction);
          
        // Re-sort
        updatedTransactions.sort((a, b) => b.date.compareTo(a.date));
        
        final totalBalance = _calculateBalance(updatedTransactions);
        
        emit(state.copyWith(
          status: TransactionStatus.success,
          allTransactions: updatedTransactions,
          filteredTransactions: _applyFilter(
            updatedTransactions,
            state.currentFilter,
            state.startDate,
            state.endDate,
          ),
          totalBalance: totalBalance,
        ));
      },
    );
  }

  void _onFilterTransactions(
    FilterTransactions event,
    Emitter<TransactionState> emit,
  ) {
    emit(state.copyWith(
      currentFilter: event.filter,
      filteredTransactions: _applyFilter(
        state.allTransactions,
        event.filter,
        state.startDate,
        state.endDate,
      ),
    ));
  }
  
  void _onFilterByDateRange(
    FilterByDateRange event,
    Emitter<TransactionState> emit,
  ) {
    emit(state.copyWith(
      startDate: () => event.startDate,
      endDate: () => event.endDate,
      filteredTransactions: _applyFilter(
        state.allTransactions,
        state.currentFilter,
        event.startDate,
        event.endDate,
      ),
    ));
  }
  
  /// Calculate total balance from a list of transactions
  /// Income is added, Expense is subtracted
  double _calculateBalance(List<Transaction> transactions) {
    return transactions.fold(0.0, (balance, transaction) {
      if (transaction.isIncome) {
        return balance + transaction.amount;
      } else {
        return balance - transaction.amount;
      }
    });
  }
  
  /// Filter transactions based on type and date range
  List<Transaction> _applyFilter(
    List<Transaction> transactions,
    TransactionFilter filter,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    List<Transaction> filtered = transactions;

    // Filter by type
    if (filter != TransactionFilter.all) {
      final isIncomeFilter = filter == TransactionFilter.income;
      filtered = filtered.where((t) => t.isIncome == isIncomeFilter).toList();
    }

    // Filter by date range
    if (startDate != null) {
      filtered = filtered.where((t) => 
        t.date.isAfter(startDate) || t.date.isAtSameMomentAs(startDate)
      ).toList();
    }
    
    if (endDate != null) {
      // Set endDate to end of day to include transactions on that day
      final endOfDay = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
      filtered = filtered.where((t) => 
        t.date.isBefore(endOfDay) || t.date.isAtSameMomentAs(endOfDay)
      ).toList();
    }

    return filtered;
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    final result = await _repository.updateTransaction(event.transaction);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (_) {
        final updatedTransactions = state.allTransactions.map((t) {
          return t.id == event.transaction.id ? event.transaction : t;
        }).toList();

        // Re-sort in case date changed
        updatedTransactions.sort((a, b) => b.date.compareTo(a.date));
        
        final totalBalance = _calculateBalance(updatedTransactions);
        
        emit(state.copyWith(
          status: TransactionStatus.success,
          allTransactions: updatedTransactions,
          filteredTransactions: _applyFilter(
            updatedTransactions,
            state.currentFilter,
            state.startDate,
            state.endDate,
          ),
          totalBalance: totalBalance,
        ));
      },
    );
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    final result = await _repository.deleteTransaction(event.id);

    result.fold(
      (failure) => emit(state.copyWith(
        status: TransactionStatus.failure,
        errorMessage: failure.message,
      )),
      (_) {
        final updatedTransactions = state.allTransactions
            .where((t) => t.id != event.id)
            .toList();
            
        final totalBalance = _calculateBalance(updatedTransactions);
        
        emit(state.copyWith(
          status: TransactionStatus.success,
          allTransactions: updatedTransactions,
          filteredTransactions: _applyFilter(
            updatedTransactions,
            state.currentFilter,
            state.startDate,
            state.endDate,
          ),
          totalBalance: totalBalance,
        ));
      },
    );
  }
}
