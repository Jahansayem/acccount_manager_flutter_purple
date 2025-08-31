import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';

class UpdateExpenseUseCase {
  final ExpenseRepository repository;

  UpdateExpenseUseCase(this.repository);

  Future<void> call(ExpenseEntity expense) async {
    return await repository.updateExpense(expense);
  }
}


