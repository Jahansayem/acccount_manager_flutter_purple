import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:account_manager/data/datasources/expense_remote_datasource.dart';
import 'package:account_manager/data/models/expense_model.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}
class MockPostgrestFilterBuilder extends Mock implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {}
class MockPostgrestResponse extends Mock implements PostgrestResponse {}

void main() {
  late ExpenseRemoteDataSourceImpl dataSource;
  late MockSupabaseClient mockSupabaseClient;
  late MockPostgrestFilterBuilder mockPostgrestFilterBuilder;

  setUp(() {
    mockSupabaseClient = MockSupabaseClient();
    mockPostgrestFilterBuilder = MockPostgrestFilterBuilder();
    dataSource = ExpenseRemoteDataSourceImpl(mockSupabaseClient);

    when(mockSupabaseClient.from(any)).thenReturn(mockPostgrestFilterBuilder);
    when(mockPostgrestFilterBuilder.select()).thenReturn(mockPostgrestFilterBuilder);
    when(mockPostgrestFilterBuilder.eq(any, any)).thenReturn(mockPostgrestFilterBuilder);
    when(mockPostgrestFilterBuilder.order(any, ascending: anyNamed('ascending'))).thenReturn(mockPostgrestFilterBuilder);
  });

  final tExpenseModel = ExpenseModel(
    id: '1',
    accountId: 'acc1',
    description: 'Groceries',
    amount: 50.0,
    date: DateTime(2024, 1, 1),
    category: 'Food',
  );

  group('createExpense', () {
    test('should call Supabase client to insert data', () async {
      // arrange
      when(mockPostgrestFilterBuilder.insert(any)).thenAnswer((_) async => MockPostgrestResponse());

      // act
      await dataSource.createExpense(tExpenseModel);

      // assert
      verify(mockSupabaseClient.from('expenses')).called(1);
      verify(mockPostgrestFilterBuilder.insert(tExpenseModel.toJson())).called(1);
    });
  });

  group('getExpenses', () {
    test('should return a list of ExpenseModels from Supabase', () async {
      // arrange
      final List<Map<String, dynamic>> supabaseResponse = [
        {
          'id': '1',
          'account_id': 'acc1',
          'description': 'Groceries',
          'amount': 50.0,
          'date': '2024-01-01T00:00:00.000Z',
          'category': 'Food',
        }
      ];
      when(mockPostgrestFilterBuilder.select()).thenAnswer((_) async => supabaseResponse);

      // act
      final result = await dataSource.getExpenses('acc1');

      // assert
      expect(result, [tExpenseModel]);
      verify(mockSupabaseClient.from('expenses')).called(1);
      verify(mockPostgrestFilterBuilder.select()).called(1);
      verify(mockPostgrestFilterBuilder.eq('account_id', 'acc1')).called(1);
      verify(mockPostgrestFilterBuilder.order('date', ascending: false)).called(1);
    });
  });

  group('updateExpense', () {
    test('should call Supabase client to update data', () async {
      // arrange
      when(mockPostgrestFilterBuilder.update(any)).thenReturn(mockPostgrestFilterBuilder);
      when(mockPostgrestFilterBuilder.eq(any, any)).thenAnswer((_) async => MockPostgrestResponse());

      // act
      await dataSource.updateExpense(tExpenseModel);

      // assert
      verify(mockSupabaseClient.from('expenses')).called(1);
      verify(mockPostgrestFilterBuilder.update(tExpenseModel.toJson())).called(1);
      verify(mockPostgrestFilterBuilder.eq('id', tExpenseModel.id)).called(1);
    });
  });

  group('deleteExpense', () {
    test('should call Supabase client to delete data', () async {
      // arrange
      when(mockPostgrestFilterBuilder.delete()).thenReturn(mockPostgrestFilterBuilder);
      when(mockPostgrestFilterBuilder.eq(any, any)).thenAnswer((_) async => MockPostgrestResponse());

      // act
      await dataSource.deleteExpense('1');

      // assert
      verify(mockSupabaseClient.from('expenses')).called(1);
      verify(mockPostgrestFilterBuilder.delete()).called(1);
      verify(mockPostgrestFilterBuilder.eq('id', '1')).called(1);
    });
  });
}


