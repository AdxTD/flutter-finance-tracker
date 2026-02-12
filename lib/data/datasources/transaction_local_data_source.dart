import 'package:hive/hive.dart';
import 'package:finance_tracker/data/models/transaction_model.dart';

/// Abstract interface for local transaction data operations
abstract class TransactionLocalDataSource {
  /// Get all transactions from local storage
  Future<List<TransactionModel>> getTransactions();

  /// Add a transaction to local storage
  Future<void> addTransaction(TransactionModel transaction);

  /// Delete a transaction from local storage by ID
  Future<void> deleteTransaction(String id);

  /// Update a transaction in local storage
  Future<void> updateTransaction(TransactionModel transaction);
}

/// Implementation of TransactionLocalDataSource using Hive
class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final Box<TransactionModel> transactionBox;

  TransactionLocalDataSourceImpl(this.transactionBox);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    return transactionBox.values.toList();
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await transactionBox.delete(id);
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }
}
