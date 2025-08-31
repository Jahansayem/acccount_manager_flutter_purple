import 'package:account_manager/domain/repositories/financial_record_repository.dart';

class GetTotalExpensesUseCase {
  final FinancialRecordRepository repository;

  GetTotalExpensesUseCase(this.repository);

  Future<double> call(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await repository.getTotalExpenses(userId, startDate: startDate, endDate: endDate);
  }
}


