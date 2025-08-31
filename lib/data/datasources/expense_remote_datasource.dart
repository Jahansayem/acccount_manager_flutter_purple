import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/data/models/expense_model.dart';

abstract class ExpenseRemoteDataSource {
  Future<void> createExpense(ExpenseModel expense);
  Future<List<ExpenseModel>> getExpenses(String accountId);
  Future<void> updateExpense(ExpenseModel expense);
  Future<void> deleteExpense(String expenseId);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  final SupabaseClient supabaseClient;

  ExpenseRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<void> createExpense(ExpenseModel expense) async {
    await supabaseClient.from('expenses').insert(expense.toJson());
  }

  @override
  Future<List<ExpenseModel>> getExpenses(String accountId) async {
    final response = await supabaseClient
        .from('expenses')
        .select()
        .eq('account_id', accountId)
        .order('date', ascending: false);

    return response.map((json) => ExpenseModel.fromJson(json)).toList();
  }

  @override
  Future<void> updateExpense(ExpenseModel expense) async {
    await supabaseClient
        .from('expenses')
        .update(expense.toJson())
        .eq('id', expense.id);
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    await supabaseClient.from('expenses').delete().eq('id', expenseId);
  }
}


