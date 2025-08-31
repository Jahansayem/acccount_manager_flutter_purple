import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';
import 'package:account_manager/data/datasources/expense_remote_datasource.dart';
import 'package:account_manager/data/datasources/expense_local_datasource.dart';
import 'package:account_manager/data/models/expense_model.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseRemoteDataSource remoteDataSource;
  final ExpenseLocalDataSource localDataSource;

  ExpenseRepositoryImpl({required this.remoteDataSource, required this.localDataSource});

  @override
  Future<void> createExpense(ExpenseEntity expense) async {
    final expenseModel = ExpenseModel.fromEntity(expense);
    await remoteDataSource.createExpense(expenseModel);
    // After creating remotely, save to local
    await localDataSource.saveExpenses(expense.accountId, [...await localDataSource.getExpenses(expense.accountId), expense]);
  }

  @override
  Future<List<ExpenseEntity>> getExpenses(String accountId) async {
    try {
      final remoteExpenses = await remoteDataSource.getExpenses(accountId);
      await localDataSource.saveExpenses(accountId, remoteExpenses);
      return remoteExpenses;
    } catch (e) {
      // If remote fails, try to get from local
      return await localDataSource.getExpenses(accountId);
    }
  }

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {
    final expenseModel = ExpenseModel.fromEntity(expense);
    await remoteDataSource.updateExpense(expenseModel);
    // After updating remotely, update local
    final currentExpenses = await localDataSource.getExpenses(expense.accountId);
    final updatedList = currentExpenses.map((exp) => exp.id == expense.id ? expense : exp).toList();
    await localDataSource.saveExpenses(expense.accountId, updatedList);
  }

  @override
  Future<void> deleteExpense(String expenseId, String accountId) async {
    await remoteDataSource.deleteExpense(expenseId);
    // After deleting remotely, delete from local
    final currentExpenses = await localDataSource.getExpenses(accountId);
    final updatedList = currentExpenses.where((exp) => exp.id != expenseId).toList();
    await localDataSource.saveExpenses(accountId, updatedList);
  }
}


