import 'package:hive/hive.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';

abstract class ExpenseLocalDataSource {
  Future<List<ExpenseEntity>> getExpenses(String accountId);
  Future<void> saveExpenses(String accountId, List<ExpenseEntity> expenses);
  Future<void> clearExpenses(String accountId);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  final Box<ExpenseEntity> expenseBox;

  ExpenseLocalDataSourceImpl(this.expenseBox);

  @override
  Future<List<ExpenseEntity>> getExpenses(String accountId) async {
    return expenseBox.values.where((expense) => expense.accountId == accountId).toList();
  }

  @override
  Future<void> saveExpenses(String accountId, List<ExpenseEntity> expenses) async {
    // Remove existing expenses for this account before adding new ones
    final keysToRemove = expenseBox.values
        .where((expense) => expense.accountId == accountId)
        .map((expense) => expense.key)
        .toList();
    await expenseBox.deleteAll(keysToRemove);

    await expenseBox.addAll(expenses);
  }

  @override
  Future<void> clearExpenses(String accountId) async {
    final keysToRemove = expenseBox.values
        .where((expense) => expense.accountId == accountId)
        .map((expense) => expense.key)
        .toList();
    await expenseBox.deleteAll(keysToRemove);
  }
}


