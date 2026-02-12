import 'package:finance_tracker/core/injection_container.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
              // Balance Card Placeholder
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: Text(
                      'Total Balance: \$0.00',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Filter Chips Placeholder
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: const [
                  Chip(label: Text('All')),
                  Chip(label: Text('Income')),
                  Chip(label: Text('Expense')),
                ],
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
