import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/core/services/supabase_service.dart';
import 'package:account_manager/data/datasources/account_remote_datasource.dart';
import 'package:account_manager/data/datasources/account_local_datasource.dart';
import 'package:account_manager/data/datasources/customer_local_datasource.dart';
import 'package:account_manager/data/datasources/expense_remote_datasource.dart';
import 'package:account_manager/data/datasources/expense_local_datasource.dart';
import 'package:account_manager/data/datasources/financial_record_remote_datasource.dart';
import 'package:account_manager/data/datasources/financial_record_local_datasource.dart';
import 'package:account_manager/data/repositories/account_repository_impl.dart';
import 'package:account_manager/data/repositories/expense_repository_impl.dart';
import 'package:account_manager/data/repositories/financial_record_repository_impl.dart';
import 'package:account_manager/domain/repositories/account_repository.dart';
import 'package:account_manager/domain/repositories/expense_repository.dart';
import 'package:account_manager/domain/repositories/financial_record_repository.dart';
import 'package:account_manager/core/services/hive_service.dart';
import 'package:hive/hive.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';

// Mock implementations for local data sources (temporary)
class MockAccountLocalDataSource implements AccountLocalDataSource {
  @override
  Future<List<AccountEntity>> getAccounts() async => [];

  @override
  Future<void> saveAccounts(List<AccountEntity> accounts) async {}

  @override
  Future<void> clearAccounts() async {}
}

class MockCustomerLocalDataSource implements CustomerLocalDataSource {
  @override
  Future<List<CustomerEntity>> getCustomers(String accountId) async => [];

  @override
  Future<List<CustomerEntity>> getCustomersForAccount(String accountId) async =>
      [];

  @override
  Future<void> saveCustomers(
      String accountId, List<CustomerEntity> customers) async {}

  @override
  Future<void> clearCustomers(String accountId) async {}
}

class MockExpenseLocalDataSource implements ExpenseLocalDataSource {
  @override
  Future<List<ExpenseEntity>> getExpenses(String accountId) async => [];

  @override
  Future<List<ExpenseEntity>> getExpensesForAccount(String accountId) async =>
      [];

  @override
  Future<void> saveExpenses(
      String accountId, List<ExpenseEntity> expenses) async {}

  @override
  Future<void> clearExpenses(String accountId) async {}
}

class MockFinancialRecordLocalDataSource
    implements FinancialRecordLocalDataSource {
  @override
  Future<List<FinancialRecordEntity>> getFinancialRecords(
          String userId) async =>
      [];

  @override
  Future<void> saveFinancialRecords(
      String userId, List<FinancialRecordEntity> records) async {}

  @override
  Future<void> clearFinancialRecords(String userId) async {}
}

// Supabase Client Provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Hive Service Provider
final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());

// Account Local Data Source Provider (using dynamic box temporarily)
final accountLocalDataSourceProvider = Provider<AccountLocalDataSource>((ref) {
  // Return a mock implementation for now since we don't have typed adapters
  return MockAccountLocalDataSource();
});

// Account Remote Data Source Provider
final accountRemoteDataSourceProvider =
    Provider<AccountRemoteDataSource>((ref) {
  return const SupabaseAccountRemoteDataSource();
});

// Customer Local Data Source Provider
final customerLocalDataSourceProvider =
    Provider<CustomerLocalDataSource>((ref) {
  return MockCustomerLocalDataSource();
});

// Account Repository Provider
final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  final remoteDataSource = ref.watch(accountRemoteDataSourceProvider);
  final localDataSource = ref.watch(accountLocalDataSourceProvider);
  final customerLocalDataSource = ref.watch(customerLocalDataSourceProvider);
  return AccountRepositoryImpl(
      remoteDataSource, localDataSource, customerLocalDataSource);
});

// Expense Local Data Source Provider
final expenseLocalDataSourceProvider = Provider<ExpenseLocalDataSource>((ref) {
  return MockExpenseLocalDataSource();
});

// Expense Remote Data Source Provider
final expenseRemoteDataSourceProvider =
    Provider<ExpenseRemoteDataSource>((ref) {
  return ExpenseRemoteDataSourceImpl(ref.read(supabaseClientProvider));
});

// Expense Repository Provider
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final remoteDataSource = ref.watch(expenseRemoteDataSourceProvider);
  final localDataSource = ref.watch(expenseLocalDataSourceProvider);
  return ExpenseRepositoryImpl(
      remoteDataSource: remoteDataSource, localDataSource: localDataSource);
});

// Financial Record Local Data Source Provider
final financialRecordLocalDataSourceProvider =
    Provider<FinancialRecordLocalDataSource>((ref) {
  return MockFinancialRecordLocalDataSource();
});

// Financial Record Remote Data Source Provider
final financialRecordRemoteDataSourceProvider =
    Provider<FinancialRecordRemoteDataSource>((ref) {
  return FinancialRecordRemoteDataSourceImpl(ref.read(supabaseClientProvider));
});

// Financial Record Repository Provider
final financialRecordRepositoryProvider =
    Provider<FinancialRecordRepository>((ref) {
  final remoteDataSource = ref.watch(financialRecordRemoteDataSourceProvider);
  final localDataSource = ref.watch(financialRecordLocalDataSourceProvider);
  return FinancialRecordRepositoryImpl(
      remoteDataSource: remoteDataSource, localDataSource: localDataSource);
});
