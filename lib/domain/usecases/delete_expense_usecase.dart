import 'package:account_manager/domain/repositories/expense_repository.dart';

class DeleteExpenseUseCase {
  final ExpenseRepository repository;

  DeleteExpenseUseCase(this.repository);

  Future<void> call(String expenseId, String accountId) async {
    return await repository.deleteExpense(expenseId, accountId);
  }
}


