import 'package:hive/hive.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';

abstract class FinancialRecordLocalDataSource {
  Future<List<FinancialRecordEntity>> getFinancialRecords(String userId);
  Future<void> saveFinancialRecords(String userId, List<FinancialRecordEntity> records);
  Future<void> clearFinancialRecords(String userId);
}

class FinancialRecordLocalDataSourceImpl implements FinancialRecordLocalDataSource {
  final Box<FinancialRecordEntity> financialRecordBox;

  FinancialRecordLocalDataSourceImpl(this.financialRecordBox);

  @override
  Future<List<FinancialRecordEntity>> getFinancialRecords(String userId) async {
    return financialRecordBox.values.where((record) => record.userId == userId).toList();
  }

  @override
  Future<void> saveFinancialRecords(String userId, List<FinancialRecordEntity> records) async {
    // Remove existing records for this user before adding new ones
    final keysToRemove = financialRecordBox.values
        .where((record) => record.userId == userId)
        .map((record) => record.key)
        .toList();
    await financialRecordBox.deleteAll(keysToRemove);

    await financialRecordBox.addAll(records);
  }

  @override
  Future<void> clearFinancialRecords(String userId) async {
    final keysToRemove = financialRecordBox.values
        .where((record) => record.userId == userId)
        .map((record) => record.key)
        .toList();
    await financialRecordBox.deleteAll(keysToRemove);
  }
}


