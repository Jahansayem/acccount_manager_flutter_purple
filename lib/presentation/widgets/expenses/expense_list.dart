import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/presentation/providers/expense_provider.dart';
import 'package:intl/intl.dart';

class ExpenseList extends ConsumerWidget {
  final List<ExpenseEntity> expenses;

  const ExpenseList({super.key, required this.expenses});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(expense.description),
            subtitle: Text(
                '${expense.category} - ${DateFormat('MMM dd, yyyy').format(expense.date)}'),
            trailing: Text('\$${expense.amount.toStringAsFixed(2)}'),
            onTap: () {
              context.go(
                '/expenses/edit',
                extra: {
                  'accountId': expense.accountId,
                  'expense': expense,
                },
              );
            },
            onLongPress: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Expense"),
                  content: Text("Are you sure you want to delete ${expense.description}?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(expenseNotifierProvider.notifier).deleteExpense(expense.id, expense.accountId);
              }
            },
          ),
        );
      },
    );
  }
}


