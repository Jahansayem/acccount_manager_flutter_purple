import 'package:account_manager/domain/repositories/financial_record_repository.dart';

class GetExpensesByCategoryUseCase {
  final FinancialRecordRepository repository;

  GetExpensesByCategoryUseCase(this.repository);

  Future<Map<String, double>> call(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await repository.getExpensesByCategory(userId, startDate: startDate, endDate: endDate);
  }
}


