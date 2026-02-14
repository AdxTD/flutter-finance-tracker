import 'package:finance_tracker/presentation/bloc/transaction_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finance_tracker/presentation/bloc/transaction_bloc.dart';

class FilterBar extends StatelessWidget {
  final TransactionFilter currentFilter;

  const FilterBar({
    super.key,
    required this.currentFilter,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildFilterChip(
            context,
            label: 'All',
            value: TransactionFilter.all,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Income',
            value: TransactionFilter.income,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Expense',
            value: TransactionFilter.expense,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required TransactionFilter value,
  }) {
    final isSelected = currentFilter == value;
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
