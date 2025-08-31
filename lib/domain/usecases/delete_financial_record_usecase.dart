import 'package:account_manager/domain/repositories/financial_record_repository.dart';

class DeleteFinancialRecordUseCase {
  final FinancialRecordRepository repository;

  DeleteFinancialRecordUseCase(this.repository);

  Future<void> call(String recordId, String userId) async {
    return await repository.deleteFinancialRecord(recordId, userId);
  }
}


