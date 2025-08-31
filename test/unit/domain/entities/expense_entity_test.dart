import 'package:flutter_test/flutter_test.dart';
import 'package:account_manager/domain/entities/expense_entity.dart';

void main() {
  group('ExpenseEntity', () {
    test('should be a subclass of Equatable', () {
      const expense = ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        description: 'Groceries',
        amount: 50.0,
        date: DateTime(2024, 1, 1),
        category: 'Food',
      );
      expect(expense, isA<Equatable>());
    });

    test('should have correct props for equality', () {
      const expense1 = ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        description: 'Groceries',
        amount: 50.0,
        date: DateTime(2024, 1, 1),
        category: 'Food',
      );
      const expense2 = ExpenseEntity(
        id: '1',
        accountId: 'acc1',
        description: 'Groceries',
        amount: 50.0,
        date: DateTime(2024, 1, 1),
        category: 'Food',
      );
      const expense3 = ExpenseEntity(
        id: '2',
        accountId: 'acc2',
        description: 'Rent',
        amount: 1000.0,
        date: DateTime(2024, 1, 1),
        category: 'Housing',
      );

      expect(expense1, equals(expense2));
      expect(expense1, isNot(equals(expense3)));
    });
  });
}


