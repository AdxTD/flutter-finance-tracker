import 'package:finance_tracker/domain/entities/transaction.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A list item widget that displays details for a single transaction.
/// 
/// Shows the title, category, date, and amount with color-coding based on 
/// whether it's an income or expense.
class TransactionListTile extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionListTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '€');
    final dateFormat = DateFormat.yMMMd();

    final isIncome = transaction.isIncome;
    final color = isIncome ? Colors.green : Colors.red;
    final prefix = isIncome ? '+' : '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
      elevation: 0, // Flat look for list items
      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isIncome 
              ? Colors.green.withOpacity(0.1) 
              : Colors.red.withOpacity(0.1),
          child: Icon(
            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: color,
          ),
        ),
        title: Text(
          transaction.title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(transaction.category),
            Text(
              dateFormat.format(transaction.date),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: Text(
          '$prefix${currencyFormat.format(transaction.amount)}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
