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
      act: (bloc) => bloc.add(LoadTransactions()),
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
      act: (bloc) => bloc.add(LoadTransactions()),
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
    final tLoadedState = TransactionState(
      status: TransactionStatus.success,
      allTransactions: tTransactionsSorted,
      filteredTransactions: tTransactionsSorted,
      totalBalance: 800.0,
    );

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
        bloc.add(LoadTransactions());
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
}
