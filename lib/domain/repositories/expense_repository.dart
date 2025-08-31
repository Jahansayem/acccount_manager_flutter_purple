import 'package:account_manager/domain/entities/expense_entity.dart';

abstract class ExpenseRepository {
  Future<void> createExpense(ExpenseEntity expense);
  Future<List<ExpenseEntity>> getExpenses(String accountId);
  Future<void> updateExpense(ExpenseEntity expense);
  Future<void> deleteExpense(String expenseId, String accountId);
}


