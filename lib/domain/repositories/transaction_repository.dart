import 'package:dartz/dartz.dart';
import 'package:finance_tracker/core/error/failures.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:finance_tracker/domain/entities/create_transaction_params.dart';

/// Abstract repository interface for transaction data operations
/// 
/// Defines the contract for transaction data access without specifying
/// the implementation details (following Clean Architecture principles)
abstract class TransactionRepository {
  /// Get all transactions
  /// 
  /// Returns [Right] with list of transactions on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, List<Transaction>>> getTransactions();

  /// Add a new transaction
  /// 
  /// Returns [Right] with the created [Transaction] on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, Transaction>> addTransaction(CreateTransactionParams params);

  /// Delete a transaction by ID
  /// 
  /// Returns [Right] with void on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, void>> deleteTransaction(String id);

  /// Update an existing transaction
  /// 
  /// Returns [Right] with void on success
  /// Returns [Left] with [Failure] on error
  Future<Either<Failure, void>> updateTransaction(Transaction transaction);
}
