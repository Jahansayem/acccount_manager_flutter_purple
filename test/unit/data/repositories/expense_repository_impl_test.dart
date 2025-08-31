import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:account_manager/data/datasources/expense_remote_datasource.dart';
import 'package:account_manager/data/datasources/expense_local_datasource.dart';
import 'package:account_manager/data/repositories/expense_repository_impl.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';

import 'expense_repository_impl_test.mocks.dart';

@GenerateMocks([ExpenseRemoteDataSource, ExpenseLocalDataSource])
void main() {
  late ExpenseRepositoryImpl repository;
  late MockExpenseRemoteDataSource mockRemoteDataSource;
  late MockExpenseLocalDataSource mockLocalDataSource;

  setUp(() {
    mockRemoteDataSource = MockExpenseRemoteDataSource();
    mockLocalDataSource = MockExpenseLocalDataSource();
    repository = ExpenseRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  final tExpense = ExpenseEntity(
    id: '1',
    accountId: 'acc1',
    amount: 100.0,
    category: 'Food',
    date: DateTime.now(),
    description: 'Lunch',
  );

  group('createExpense', () {
    test('should call remote and local data sources to create expense', () async {
      when(mockRemoteDataSource.createExpense(any)).thenAnswer((_) async => Future.value());
      when(mockLocalDataSource.getExpenses(any)).thenAnswer((_) async => []);
      when(mockLocalDataSource.saveExpenses(any, any)).thenAnswer((_) async => Future.value());

      await repository.createExpense(tExpense);

      verify(mockRemoteDataSource.createExpense(any)).called(1);
      verify(mockLocalDataSource.getExpenses(tExpense.accountId)).called(1);
      verify(mockLocalDataSource.saveExpenses(tExpense.accountId, [tExpense])).called(1);
    });
  });

  group('getExpenses', () {
    test('should return remote data when successful and cache locally', () async {
      when(mockRemoteDataSource.getExpenses(any)).thenAnswer((_) async => [tExpense]);
      when(mockLocalDataSource.saveExpenses(any, any)).thenAnswer((_) async => Future.value());

      final result = await repository.getExpenses('acc1');

      expect(result, [tExpense]);
      verify(mockRemoteDataSource.getExpenses('acc1')).called(1);
      verify(mockLocalDataSource.saveExpenses('acc1', [tExpense])).called(1);
    });

    test('should return local data when remote data source throws an exception', () async {
      when(mockRemoteDataSource.getExpenses(any)).thenThrow(Exception('Remote error'));
      when(mockLocalDataSource.getExpenses(any)).thenAnswer((_) async => [tExpense]);

      final result = await repository.getExpenses('acc1');

      expect(result, [tExpense]);
      verify(mockRemoteDataSource.getExpenses('acc1')).called(1);
      verify(mockLocalDataSource.getExpenses('acc1')).called(1);
      verifyNoMoreInteractions(mockLocalDataSource);
    });
  });

  group('updateExpense', () {
    test('should call remote and local data sources to update expense', () async {
      final updatedExpense = tExpense.copyWith(amount: 120.0);
      when(mockRemoteDataSource.updateExpense(any)).thenAnswer((_) async => Future.value());
      when(mockLocalDataSource.getExpenses(any)).thenAnswer((_) async => [tExpense]);
      when(mockLocalDataSource.saveExpenses(any, any)).thenAnswer((_) async => Future.value());

      await repository.updateExpense(updatedExpense);

      verify(mockRemoteDataSource.updateExpense(any)).called(1);
      verify(mockLocalDataSource.getExpenses(updatedExpense.accountId)).called(1);
      verify(mockLocalDataSource.saveExpenses(updatedExpense.accountId, [updatedExpense])).called(1);
    });
  });

  group('deleteExpense', () {
    test('should call remote and local data sources to delete expense', () async {
      when(mockRemoteDataSource.deleteExpense(any)).thenAnswer((_) async => Future.value());
      when(mockLocalDataSource.getExpenses(any)).thenAnswer((_) async => [tExpense]);
      when(mockLocalDataSource.saveExpenses(any, any)).thenAnswer((_) async => Future.value());

      await repository.deleteExpense(tExpense.id!, tExpense.accountId);

      verify(mockRemoteDataSource.deleteExpense(tExpense.id!)).called(1);
      verify(mockLocalDataSource.getExpenses(tExpense.accountId)).called(1);
      verify(mockLocalDataSource.saveExpenses(tExpense.accountId, [])).called(1);
    });
  });
}


