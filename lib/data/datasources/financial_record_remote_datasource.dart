import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/data/models/financial_record_model.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

abstract class FinancialRecordRemoteDataSource {
  Future<void> createFinancialRecord(FinancialRecordModel record);
  Future<List<FinancialRecordModel>> getFinancialRecords(String userId);
  Future<void> updateFinancialRecord(FinancialRecordModel record);
  Future<void> deleteFinancialRecord(String recordId);
  Future<double> getTotalIncome(String userId,
      {DateTime? startDate, DateTime? endDate});
  Future<double> getTotalExpenses(String userId,
      {DateTime? startDate, DateTime? endDate});
  Future<Map<String, double>> getExpensesByCategory(String userId,
      {DateTime? startDate, DateTime? endDate});
  Future<Map<String, double>> getIncomeByCustomer(String userId,
      {DateTime? startDate, DateTime? endDate});
}

class FinancialRecordRemoteDataSourceImpl
    implements FinancialRecordRemoteDataSource {
  final SupabaseClient supabaseClient;

  FinancialRecordRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<void> createFinancialRecord(FinancialRecordModel record) async {
    await supabaseClient.from('financial_records').insert(record.toJson());
  }

  @override
  Future<List<FinancialRecordModel>> getFinancialRecords(String userId) async {
    final response = await supabaseClient
        .from('financial_records')
        .select()
        .eq('user_id', userId)
        .order('transaction_date', ascending: false);

    return response.map((json) => FinancialRecordModel.fromJson(json)).toList();
  }

  @override
  Future<void> updateFinancialRecord(FinancialRecordModel record) async {
    await supabaseClient
        .from('financial_records')
        .update(record.toJson())
        .eq('id', record.id);
  }

  @override
  Future<void> deleteFinancialRecord(String recordId) async {
    await supabaseClient.from('financial_records').delete().eq('id', recordId);
  }

  @override
  Future<double> getTotalIncome(String userId,
      {DateTime? startDate, DateTime? endDate}) async {
    var query = supabaseClient
        .from('financial_records')
        .select('amount')
        .eq('user_id', userId)
        .eq('record_type', RecordType.income.name);

    if (startDate != null) {
      query = query.gte('transaction_date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('transaction_date', endDate.toIso8601String());
    }

    final response = await query;

    double total = 0.0;
    for (var item in response) {
      total += (item['amount'] as num).toDouble();
    }
    return total;
  }

  @override
  Future<double> getTotalExpenses(String userId,
      {DateTime? startDate, DateTime? endDate}) async {
    var query = supabaseClient
        .from('financial_records')
        .select('amount')
        .eq('user_id', userId)
        .eq('record_type', RecordType.expense.name);

    if (startDate != null) {
      query = query.gte('transaction_date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('transaction_date', endDate.toIso8601String());
    }

    final response = await query;

    double total = 0.0;
    for (var item in response) {
      total += (item['amount'] as num).toDouble();
    }
    return total;
  }

  @override
  Future<Map<String, double>> getExpensesByCategory(String userId,
      {DateTime? startDate, DateTime? endDate}) async {
    var query = supabaseClient
        .from('financial_records')
        .select('amount, expense_category_id')
        .eq('user_id', userId)
        .eq('record_type', RecordType.expense.name);

    if (startDate != null) {
      query = query.gte('transaction_date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('transaction_date', endDate.toIso8601String());
    }

    final response = await query;

    final Map<String, double> expensesByCategory = {};
    for (var item in response) {
      final categoryId = item['expense_category_id'] as String?;
      if (categoryId != null) {
        // Fetch category name from expense_categories table
        final categoryResponse = await supabaseClient
            .from('expense_categories')
            .select('name')
            .eq('id', categoryId)
            .single();
        final categoryName = categoryResponse['name'] as String;
        expensesByCategory.update(
            categoryName, (value) => value + (item['amount'] as num).toDouble(),
            ifAbsent: () => (item['amount'] as num).toDouble());
      }
    }
    return expensesByCategory;
  }

  @override
  Future<Map<String, double>> getIncomeByCustomer(String userId,
      {DateTime? startDate, DateTime? endDate}) async {
    var query = supabaseClient
        .from('financial_records')
        .select('amount, customer_id')
        .eq('user_id', userId)
        .eq('record_type', RecordType.income.name);

    if (startDate != null) {
      query = query.gte('transaction_date', startDate.toIso8601String());
    }
    if (endDate != null) {
      query = query.lte('transaction_date', endDate.toIso8601String());
    }

    final response = await query;

    final Map<String, double> incomeByCustomer = {};
    for (var item in response) {
      final customerId = item['customer_id'] as String?;
      if (customerId != null) {
        // Fetch customer name from customers table
        final customerResponse = await supabaseClient
            .from('customers')
            .select('customer_name')
            .eq('id', customerId)
            .single();
        final customerName = customerResponse['customer_name'] as String;
        incomeByCustomer.update(
            customerName, (value) => value + (item['amount'] as num).toDouble(),
            ifAbsent: () => (item['amount'] as num).toDouble());
      }
    }
    return incomeByCustomer;
  }
}
