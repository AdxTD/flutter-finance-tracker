import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:finance_tracker/presentation/bloc/transaction_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';
import 'package:intl/intl.dart';

/// A horizontal bar of filter chips for categorizing transactions by type
/// (All, Income, Expense) and displaying selected date range filters.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      buildWhen: (previous, current) =>
          previous.currentFilter != current.currentFilter ||
          previous.startDate != current.startDate ||
          previous.endDate != current.endDate,
      builder: (context, state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFilterChip(
                context,
                label: 'All',
                value: TransactionFilter.all,
                isSelected: state.currentFilter == TransactionFilter.all,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                label: 'Income',
                value: TransactionFilter.income,
                isSelected: state.currentFilter == TransactionFilter.income,
              ),
              const SizedBox(width: 8),
              _buildFilterChip(
                context,
                label: 'Expense',
                value: TransactionFilter.expense,
                isSelected: state.currentFilter == TransactionFilter.expense,
              ),
              if (state.startDate != null && state.endDate != null) ...[
                const SizedBox(width: 8),
                InputChip(
                  avatar: const Icon(Icons.calendar_today, size: 16),
                  label: Text(
                    '${DateFormat.yMMMd().format(state.startDate!)} - ${DateFormat.yMMMd().format(state.endDate!)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  onDeleted: () {
                    context.read<TransactionBloc>().add(
                          const FilterByDateRange(startDate: null, endDate: null),
                        );
                  },
                  deleteIconColor: Theme.of(context).colorScheme.error,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required TransactionFilter value,
    required bool isSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected && !isSelected) {
          context.read<TransactionBloc>().add(FilterTransactions(value));
        }
      },
      showCheckmark: false,
    );
  }
}
