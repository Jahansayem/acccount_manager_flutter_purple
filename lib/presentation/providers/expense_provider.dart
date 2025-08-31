import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/usecases/create_expense_usecase.dart';
import 'package:account_manager/domain/usecases/get_expenses_usecase.dart';
import 'package:account_manager/domain/usecases/update_expense_usecase.dart';
import 'package:account_manager/domain/usecases/delete_expense_usecase.dart';
import 'package:account_manager/core/providers/providers.dart';

class ExpenseNotifier extends StateNotifier<AsyncValue<List<ExpenseEntity>>> {
  final CreateExpenseUseCase _createExpenseUseCase;
  final GetExpensesUseCase _getExpensesUseCase;
  final UpdateExpenseUseCase _updateExpenseUseCase;
  final DeleteExpenseUseCase _deleteExpenseUseCase;

  ExpenseNotifier(
    this._createExpenseUseCase,
    this._getExpensesUseCase,
    this._updateExpenseUseCase,
    this._deleteExpenseUseCase,
  ) : super(const AsyncValue.loading());

  Future<void> fetchExpenses(String accountId) async {
    try {
      state = const AsyncValue.loading();
      final expenses = await _getExpensesUseCase(accountId);
      state = AsyncValue.data(expenses);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createExpense(ExpenseEntity expense) async {
    try {
      await _createExpenseUseCase(expense);
      // Re-fetch expenses to update the UI
      fetchExpenses(expense.accountId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateExpense(ExpenseEntity expense) async {
    try {
      await _updateExpenseUseCase(expense);
      // Re-fetch expenses to update the UI
      fetchExpenses(expense.accountId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteExpense(String expenseId, String accountId) async {
    try {
      await _deleteExpenseUseCase(expenseId, accountId);
      // Re-fetch expenses to update the UI
      fetchExpenses(accountId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final expenseNotifierProvider =
    StateNotifierProvider<ExpenseNotifier, AsyncValue<List<ExpenseEntity>>>(
        (ref) {
  return ExpenseNotifier(
    ref.read(createExpenseUseCaseProvider),
    ref.read(getExpensesUseCaseProvider),
    ref.read(updateExpenseUseCaseProvider),
    ref.read(deleteExpenseUseCaseProvider),
  );
});

final createExpenseUseCaseProvider = Provider<CreateExpenseUseCase>((ref) {
  return CreateExpenseUseCase(ref.read(expenseRepositoryProvider));
});

final getExpensesUseCaseProvider = Provider<GetExpensesUseCase>((ref) {
  return GetExpensesUseCase(ref.read(expenseRepositoryProvider));
});

final updateExpenseUseCaseProvider = Provider<UpdateExpenseUseCase>((ref) {
  return UpdateExpenseUseCase(ref.read(expenseRepositoryProvider));
});

final deleteExpenseUseCaseProvider = Provider<DeleteExpenseUseCase>((ref) {
  return DeleteExpenseUseCase(ref.read(expenseRepositoryProvider));
});

final expensesByAccountIdProvider =
    FutureProvider.family<List<ExpenseEntity>, String>((ref, accountId) async {
  return ref
      .watch(expenseNotifierProvider.notifier)
      ._getExpensesUseCase(accountId);
});
