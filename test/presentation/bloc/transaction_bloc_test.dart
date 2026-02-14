import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:finance_tracker/core/error/failures.dart';
import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:finance_tracker/domain/repositories/transaction_repository.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/bloc/transaction_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late TransactionBloc bloc;
  late MockTransactionRepository mockRepository;

  setUp(() {
    registerFallbackValue(Transaction(
      id: '0',
      title: 'dummy',
      amount: 0,
      category: 'dummy',
      date: DateTime.now(),
      isIncome: false,
    ));
    mockRepository = MockTransactionRepository();
    bloc = TransactionBloc(mockRepository);
  });

  tearDown(() {
    bloc.close();
  });

  final tIncome = Transaction(
    id: '1',
    title: 'Salary',
    amount: 1000.0,
    category: 'Income',
    date: DateTime(2023, 1, 1),
    isIncome: true,
  );

  final tExpense = Transaction(
    id: '2',
    title: 'Food',
    amount: 200.0,
    category: 'Food',
    date: DateTime(2023, 1, 2),
    isIncome: false,
  );

  final tTransactions = [tExpense, tIncome]; // Unsorted
  final tTransactionsSorted = [tExpense, tIncome]; // Should be sorted by date descending in bloc
  
  test('initial state should be TransactionState()', () {
    expect(bloc.state, const TransactionState());
  });

  group('LoadTransactions', () {
    blocTest<TransactionBloc, TransactionState>(
      'emits [Loading, Success] and calculates correct balance for mix of income and expenses',
      build: () {
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right(tTransactions));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTransactions()),
      verify: (_) {
        verify(() => mockRepository.getTransactions()).called(1);
      },
      expect: () => [
        const TransactionState(status: TransactionStatus.loading),
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: tTransactionsSorted, 
          filteredTransactions: tTransactionsSorted, 
          totalBalance: 800.0, // 1000 - 200 = 800
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'emits [Loading, Failure] when getting data fails',
      build: () {
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => const Left(DatabaseFailure('DB Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadTransactions()),
      expect: () => [
        const TransactionState(status: TransactionStatus.loading),
        const TransactionState(
          status: TransactionStatus.failure,
          errorMessage: 'DB Error',
        ),
      ],
    );
  });

  group('FilterTransactions', () {

    blocTest<TransactionBloc, TransactionState>(
      'updates filteredTransactions to INCOME only without calling repository',
      build: () {
        // We prepopulate the bloc with loaded transactions? 
        // Or we just rely on seed if bloc_test supported it, but we can't easily seed bloc state here.
        // Instead, we load first, then filter.
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right(tTransactions));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero); // Wait for load to finish
        bloc.add(const FilterTransactions(TransactionFilter.income));
      },
      skip: 1, // Skip loading state
      expect: () => [
        // Load Success State
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: tTransactionsSorted,
          filteredTransactions: tTransactionsSorted,
          totalBalance: 800.0,
        ),
        // Filtered State
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: tTransactionsSorted,
          filteredTransactions: [tIncome],
          totalBalance: 800.0,
          currentFilter: TransactionFilter.income,
        ),
      ],
    );
  });

  group('UpdateTransaction', () {
    final tUpdatedIncome = tIncome.copyWith(amount: 1500.0);

    blocTest<TransactionBloc, TransactionState>(
      'updates transaction, recalculates balance, and resorts list',
      build: () {
        when(() => mockRepository.updateTransaction(any()))
            .thenAnswer((_) async => const Right(null));
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right(tTransactions));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero);
        bloc.add(UpdateTransaction(tUpdatedIncome));
      },
      skip: 1, // Skip Loading state
      expect: () => [
        // Load Success State
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: tTransactionsSorted,
          filteredTransactions: tTransactionsSorted, 
          totalBalance: 800.0,
        ),
        // Update Success State
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: [tExpense, tUpdatedIncome], // Sorted: 2nd Jan (Expense), 1st Jan (Income)
          filteredTransactions: [tExpense, tUpdatedIncome],
          totalBalance: 1300.0, // 1500 - 200 = 1300
        ),
      ], 
      verify: (_) {
        verify(() => mockRepository.updateTransaction(tUpdatedIncome)).called(1);
      }
    );

    blocTest<TransactionBloc, TransactionState>(
      'emits failure when update fails',
      build: () {
        when(() => mockRepository.updateTransaction(any()))
            .thenAnswer((_) async => const Left(DatabaseFailure('Update Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(UpdateTransaction(tUpdatedIncome)),
      expect: () => [
        const TransactionState(
          status: TransactionStatus.failure,
          errorMessage: 'Update Error',
        ),
      ],
    );
  });

  group('DeleteTransaction', () {
    blocTest<TransactionBloc, TransactionState>(
      'removes transaction and updates balance',
      build: () {
        when(() => mockRepository.deleteTransaction(any()))
            .thenAnswer((_) async => const Right(null));
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right(tTransactions));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero);
        bloc.add(DeleteTransaction(tIncome.id));
      },
      skip: 1, // Skip Loading
      expect: () => [
        // Load Success
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: tTransactionsSorted, // [tExpense, tIncome]
          filteredTransactions: tTransactionsSorted,
          totalBalance: 800.0,
        ),
        // Delete Success
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: [tExpense],
          filteredTransactions: [tExpense],
          totalBalance: -200.0,
        ),
      ],
      verify: (_) {
         verify(() => mockRepository.deleteTransaction(tIncome.id)).called(1);
      }
    );

    blocTest<TransactionBloc, TransactionState>(
      'emits failure when delete fails',
      build: () {
        when(() => mockRepository.deleteTransaction(any()))
            .thenAnswer((_) async => const Left(DatabaseFailure('Delete Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteTransaction('1')),
      expect: () => [
        const TransactionState(
          status: TransactionStatus.failure,
          errorMessage: 'Delete Error',
        ),
      ],
    );
  });

  group('FilterByDateRange', () {
    final tJan1 = tIncome; // Jan 1st
    final tJan2 = tExpense; // Jan 2nd
    final tFeb1 = Transaction(
      id: '3',
      title: 'Rent',
      amount: 500,
      category: 'Rent',
      date: DateTime(2023, 2, 1),
      isIncome: false,
    );

    final allT = [tFeb1, tJan2, tJan1]; // Sorted

    blocTest<TransactionBloc, TransactionState>(
      'filters transactions correctly within date range',
      build: () {
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right([tJan1, tJan2, tFeb1]));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero);
        bloc.add(FilterByDateRange(
          startDate: DateTime(2023, 1, 1),
          endDate: DateTime(2023, 1, 31),
        ));
      },
      skip: 1, // Skip Loading
      expect: () => [
        // Load Success
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: allT,
          filteredTransactions: allT,
          totalBalance: 300.0, // 1000 - 200 - 500 = 300
        ),
        // Date Filtered (only Jan transactions)
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: allT,
          filteredTransactions: [tJan2, tJan1],
          totalBalance: 300.0,
          startDate: DateTime(2023, 1, 1),
          endDate: DateTime(2023, 1, 31),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'combines type filter and date range filter',
      build: () {
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right([tJan1, tJan2, tFeb1]));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero);
        bloc.add(const FilterTransactions(TransactionFilter.expense));
        bloc.add(FilterByDateRange(
          startDate: DateTime(2023, 1, 1),
          endDate: DateTime(2023, 1, 31),
        ));
      },
      skip: 1, // Skip Loading
      expect: () => [
        // Load Success
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: allT,
          filteredTransactions: allT,
          totalBalance: 300.0,
        ),
        // Type Filtered (Expenses only: tFeb1, tJan2)
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: allT,
          filteredTransactions: [tFeb1, tJan2],
          totalBalance: 300.0,
          currentFilter: TransactionFilter.expense,
        ),
        // Date Filtered (only Jan Expenses: tJan2)
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: allT,
          filteredTransactions: [tJan2],
          totalBalance: 300.0,
          currentFilter: TransactionFilter.expense,
          startDate: DateTime(2023, 1, 1),
          endDate: DateTime(2023, 1, 31),
        ),
      ],
    );

    blocTest<TransactionBloc, TransactionState>(
      'clears date range filter correctly',
      build: () {
        // Pre-loaded state
        final tJan1Local = tIncome;
        final tFeb1Local = Transaction(
          id: '3',
          title: 'Rent',
          amount: 500,
          category: 'Rent',
          date: DateTime(2023, 2, 1),
          isIncome: false,
        );
        when(() => mockRepository.getTransactions())
            .thenAnswer((_) async => Right([tJan1Local, tFeb1Local]));
        return bloc;
      },
      act: (bloc) async {
        bloc.add(const LoadTransactions());
        await Future.delayed(Duration.zero);
        // Apply filter
        bloc.add(FilterByDateRange(
          startDate: DateTime(2023, 1, 1),
          endDate: DateTime(2023, 1, 31),
        ));
        await Future.delayed(Duration.zero);
        // Clear filter
        bloc.add(const FilterByDateRange(startDate: null, endDate: null));
      },
      skip: 3, // Skip Loading, Initial Success, and Applied Filter state
      expect: () => [
        // Clear Filter State
        TransactionState(
          status: TransactionStatus.success,
          allTransactions: [
            Transaction(
              id: '3',
              title: 'Rent',
              amount: 500,
              category: 'Rent',
              date: DateTime(2023, 2, 1),
              isIncome: false,
            ),
            tIncome,
          ],
          filteredTransactions: [
            Transaction(
              id: '3',
              title: 'Rent',
              amount: 500,
              category: 'Rent',
              date: DateTime(2023, 2, 1),
              isIncome: false,
            ),
            tIncome,
          ],
          totalBalance: 500.0, // 1000 - 500
          startDate: null,
          endDate: null,
        ),
      ],
    );
  });
}
