import 'package:flutter_test/flutter_test.dart';
import 'package:account_manager/data/models/expense_model.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';

void main() {
  const tExpenseModel = ExpenseModel(
    id: '1',
    accountId: 'acc1',
    description: 'Groceries',
    amount: 50.0,
    date: DateTime(2024, 1, 1),
    category: 'Food',
  );

  test('should be a subclass of ExpenseEntity', () {
    expect(tExpenseModel, isA<ExpenseEntity>());
  });

  group('fromJson', () {
    test('should return a valid model when the JSON is valid', () {
      // arrange
      final Map<String, dynamic> jsonMap = {
        'id': '1',
        'account_id': 'acc1',
        'description': 'Groceries',
        'amount': 50.0,
        'date': '2024-01-01T00:00:00.000Z',
        'category': 'Food',
      };
      // act
      final result = ExpenseModel.fromJson(jsonMap);
      // assert
      expect(result, tExpenseModel);
    });
  });

  group('toJson', () {
    test('should return a JSON map containing the proper data', () {
      // arrange
      final Map<String, dynamic> expectedJsonMap = {
        'id': '1',
        'account_id': 'acc1',
        'description': 'Groceries',
        'amount': 50.0,
        'date': '2024-01-01T00:00:00.000Z',
        'category': 'Food',
      };
      // act
      final result = tExpenseModel.toJson();
      // assert
      expect(result, expectedJsonMap);
    });
  });

  group('fromEntity', () {
    test('should return a valid model from an ExpenseEntity', () {
      // arrange
      const tExpenseEntity = ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        description: 'Groceries',
        amount: 50.0,
        date: DateTime(2024, 1, 1),
        category: 'Food',
      );
      // act
      final result = ExpenseModel.fromEntity(tExpenseEntity);
      // assert
      expect(result, tExpenseModel);
    });
  });
}


