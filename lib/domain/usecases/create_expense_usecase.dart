import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';

class CreateExpenseUseCase {
  final ExpenseRepository repository;

  CreateExpenseUseCase(this.repository);

  Future<void> call(ExpenseEntity expense) async {
    return await repository.createExpense(expense);
  }
}


