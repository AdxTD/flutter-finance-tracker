import 'package:dartz/dartz.dart';
import 'package:finance_tracker/core/error/failures.dart';
import 'package:finance_tracker/data/datasources/transaction_local_data_source.dart';
import 'package:finance_tracker/data/models/transaction_model.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:finance_tracker/domain/entities/create_transaction_params.dart';
import 'package:finance_tracker/domain/repositories/transaction_repository.dart';
import 'package:uuid/uuid.dart';

/// Implementation of TransactionRepository
/// 
/// Handles data operations and converts between domain entities and data models
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions() async {
    try {
      final transactionModels = await localDataSource.getTransactions();
      final transactions = transactionModels.map((model) => model.toEntity()).toList();
      return Right(transactions);
    } catch (e) {
      return Left(DatabaseFailure('Failed to get transactions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Transaction>> addTransaction(CreateTransactionParams params) async {
    try {
      final newTransaction = TransactionModel(
        id: const Uuid().v4(),
        title: params.title,
        amount: params.amount,
        category: params.category,
        date: params.date,
        isIncome: params.isIncome,
        notes: params.notes,
      );
      
      await localDataSource.addTransaction(newTransaction);
      return Right(newTransaction.toEntity());
    } catch (e) {
      return Left(DatabaseFailure('Failed to add transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await localDataSource.deleteTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to delete transaction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      await localDataSource.updateTransaction(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure('Failed to update transaction: ${e.toString()}'));
    }
  }
}
