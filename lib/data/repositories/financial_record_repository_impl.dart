import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:account_manager/domain/repositories/financial_record_repository.dart';
import 'package:account_manager/data/datasources/financial_record_remote_datasource.dart';
import 'package:account_manager/data/datasources/financial_record_local_datasource.dart';
import 'package:account_manager/data/models/financial_record_model.dart';

class FinancialRecordRepositoryImpl implements FinancialRecordRepository {
  final FinancialRecordRemoteDataSource remoteDataSource;
  final FinancialRecordLocalDataSource localDataSource;

  FinancialRecordRepositoryImpl({required this.remoteDataSource, required this.localDataSource});

  @override
  Future<void> createFinancialRecord(FinancialRecordEntity record) async {
    final recordModel = FinancialRecordModel.fromEntity(record);
    await remoteDataSource.createFinancialRecord(recordModel);
    // After creating remotely, save to local
    await localDataSource.saveFinancialRecords(record.userId, [...await localDataSource.getFinancialRecords(record.userId), record]);
  }

  @override
  Future<List<FinancialRecordEntity>> getFinancialRecords(String userId) async {
    try {
      final remoteRecords = await remoteDataSource.getFinancialRecords(userId);
      await localDataSource.saveFinancialRecords(userId, remoteRecords);
      return remoteRecords;
    } catch (e) {
      // If remote fails, try to get from local
      return await localDataSource.getFinancialRecords(userId);
    }
  }

  @override
  Future<void> updateFinancialRecord(FinancialRecordEntity record) async {
    final recordModel = FinancialRecordModel.fromEntity(record);
    await remoteDataSource.updateFinancialRecord(recordModel);
    // After updating remotely, update local
    final currentRecords = await localDataSource.getFinancialRecords(record.userId);
    final updatedList = currentRecords.map((rec) => rec.id == record.id ? record : rec).toList();
    await localDataSource.saveFinancialRecords(record.userId, updatedList);
  }

  @override
  Future<void> deleteFinancialRecord(String recordId, String userId) async {
    await remoteDataSource.deleteFinancialRecord(recordId);
    // After deleting remotely, delete from local
    final currentRecords = await localDataSource.getFinancialRecords(userId);
    final updatedList = currentRecords.where((rec) => rec.id != recordId).toList();
    await localDataSource.saveFinancialRecords(userId, updatedList);
  }

  @override
  Future<double> getTotalIncome(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await remoteDataSource.getTotalIncome(userId, startDate: startDate, endDate: endDate);
  }

  @override
  Future<double> getTotalExpenses(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await remoteDataSource.getTotalExpenses(userId, startDate: startDate, endDate: endDate);
  }

  @override
  Future<Map<String, double>> getExpensesByCategory(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await remoteDataSource.getExpensesByCategory(userId, startDate: startDate, endDate: endDate);
  }

  @override
  Future<Map<String, double>> getIncomeByCustomer(String userId, {DateTime? startDate, DateTime? endDate}) async {
    return await remoteDataSource.getIncomeByCustomer(userId, startDate: startDate, endDate: endDate);
  }
}


