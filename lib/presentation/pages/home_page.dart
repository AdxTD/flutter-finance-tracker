import 'package:finance_tracker/core/injection_container.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/theme/theme_cubit.dart';
import 'package:finance_tracker/presentation/widgets/transaction_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/presentation/widgets/balance_card.dart';
import 'package:finance_tracker/presentation/widgets/filter_bar.dart';
import 'package:finance_tracker/presentation/bloc/transaction_state.dart';
import 'package:finance_tracker/presentation/widgets/add_transaction_bottom_sheet.dart';
import 'package:finance_tracker/presentation/widgets/category_spending_chart.dart';

/// The main dashboard of the application.
/// 
/// Displays the current balance, category filters, spending insights chart,
/// and the list of recent transactions.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TransactionBloc>(
          create: (_) => sl<TransactionBloc>()..add(const LoadTransactions()),
        ),
      ],
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Finance Tracker'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: () async {
                    final bloc = context.read<TransactionBloc>();
                    final range = await showDateRangePicker(
                      context: context,
                      initialDateRange: bloc.state.startDate != null &&
                              bloc.state.endDate != null
                          ? DateTimeRange(
                              start: bloc.state.startDate!,
                              end: bloc.state.endDate!,
                            )
                          : null,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    
                    if (range != null && context.mounted) {
                      bloc.add(
                        FilterByDateRange(
                          startDate: range.start,
                          endDate: range.end,
                        ),
                      );
                    }
                  },
                ),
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
                  
                  const FilterBar(),
                  const SizedBox(height: 16),

                  BlocBuilder<TransactionBloc, TransactionState>(
                    builder: (context, state) {
                      if (state.status == TransactionStatus.loading) return const SizedBox.shrink();
                      
                      final hasExpenses = state.filteredTransactions.any((t) => !t.isIncome);
                      
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          title: const Text('Spending Insights'),
                          leading: const Icon(Icons.pie_chart),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: hasExpenses 
                                  ? CategorySpendingChart(transactions: state.filteredTransactions)
                                  : const Center(child: Text('No expense data for current filters')),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Transaction List
                  Expanded(
                    child: BlocBuilder<TransactionBloc, TransactionState>(
                      builder: (context, state) {
                        if (state.status == TransactionStatus.loading) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (state.status == TransactionStatus.failure) {
                          return Center(child: Text('Error: ${state.errorMessage}'));
                        } else if (state.filteredTransactions.isEmpty) {
                          return const Center(
                            child: Text('No transactions found'),
                          );
                        }

                        return ListView.builder(
                          itemCount: state.filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final transaction = state.filteredTransactions[index];
                            return Dismissible(
                              key: Key(transaction.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (direction) {
                                final capturedTransaction = transaction;
                                context.read<TransactionBloc>().add(DeleteTransaction(transaction.id));

                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Transaction deleted'),
                                    action: SnackBarAction(
                                      label: 'UNDO',
                                      onPressed: () {
                                        context.read<TransactionBloc>().add(AddTransaction(capturedTransaction));
                                      },
                                    ),
                                  ),
                                );
                              },
                              background: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              child: TransactionListTile(
                                transaction: transaction,
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) => BlocProvider.value(
                                      value: context.read<TransactionBloc>(),
                                      child: AddTransactionBottomSheet(
                                        initialTransaction: transaction,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => BlocProvider.value(
                    value: context.read<TransactionBloc>(),
                    child: const AddTransactionBottomSheet(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
          );
        }
      ),
    );
  }
}
