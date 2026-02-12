import 'package:finance_tracker/core/injection_container.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/presentation/widgets/balance_card.dart';
import 'package:finance_tracker/presentation/widgets/filter_bar.dart';
import 'package:finance_tracker/presentation/bloc/transaction_state.dart';


class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>(
          create: (_) => sl<TransactionBloc>()..add(LoadTransactions()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Finance Tracker'),
          actions: [
            IconButton(
              icon: const Icon(Icons.brightness_6),
              onPressed: () {
                context.read<ThemeCubit>().toggleTheme();
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<TransactionBloc, TransactionState>(
                buildWhen: (previous, current) => 
                    previous.totalBalance != current.totalBalance,
                builder: (context, state) {
                  return BalanceCard(balance: state.totalBalance);
                },
              ),
              const SizedBox(height: 16),
              
              BlocBuilder<TransactionBloc, TransactionState>(
                buildWhen: (previous, current) => 
                    previous.currentFilter != current.currentFilter,
                builder: (context, state) {
                  return FilterBar(currentFilter: state.currentFilter);
                },
              ),
              const SizedBox(height: 16),
              
              // Transaction List Placeholder
              Expanded(
                child: const Center(
                  child: Text('No transactions yet'),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // TODO: Implement add transaction
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
