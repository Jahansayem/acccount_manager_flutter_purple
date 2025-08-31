import 'package:account_manager/domain/repositories/financial_record_repository.dart';

class GetTotalIncomeUseCase {
  final FinancialRecordRepository repository;

  GetTotalIncomeUseCase(this.repository);

  Future<double> call(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await repository.getTotalIncome(userId, startDate: startDate, endDate: endDate);
  }
}


