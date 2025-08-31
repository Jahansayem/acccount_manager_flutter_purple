import 'package:account_manager/domain/entities/financial_record_entity.dart';

abstract class FinancialRecordRepository {
  Future<void> createFinancialRecord(FinancialRecordEntity record);
  Future<List<FinancialRecordEntity>> getFinancialRecords(String userId);
  Future<void> updateFinancialRecord(FinancialRecordEntity record);
  Future<void> deleteFinancialRecord(String recordId, String userId);
  Future<double> getTotalIncome(String userId, {DateTime? startDate, DateTime? endDate});
  Future<double> getTotalExpenses(String userId, {DateTime? startDate, DateTime? endDate});
  Future<Map<String, double>> getExpensesByCategory(String userId, {DateTime? startDate, DateTime? endDate});
  Future<Map<String, double>> getIncomeByCustomer(String userId, {DateTime? startDate, DateTime? endDate});
}


