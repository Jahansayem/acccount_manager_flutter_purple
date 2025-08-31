import 'package:account_manager/domain/repositories/financial_record_repository.dart';

class GetIncomeByCustomerUseCase {
  final FinancialRecordRepository repository;

  GetIncomeByCustomerUseCase(this.repository);

  Future<Map<String, double>> call(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await repository.getIncomeByCustomer(userId, startDate: startDate, endDate: endDate);
  }
}


