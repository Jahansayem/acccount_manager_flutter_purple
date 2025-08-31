import 'package:flutter_test/flutter_test.dart';
import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

void main() {
  group('FinancialRecordEntity', () {
    test('should create a valid FinancialRecordEntity', () {
      final record = FinancialRecordEntity(
        id: '1',
        userId: 'user123',
        recordType: RecordType.income,
        amount: 100.0,
        currency: 'USD',
        description: 'Salary',
        transactionDate: DateTime.now(),
        isRecurring: false,
      );

      expect(record.id, '1');
      expect(record.userId, 'user123');
      expect(record.recordType, RecordType.income);
      expect(record.amount, 100.0);
      expect(record.currency, 'USD');
      expect(record.description, 'Salary');
      expect(record.transactionDate, isA<DateTime>());
      expect(record.isRecurring, false);
    });

    test('should have correct props for equality comparison', () {
      final date = DateTime(2024, 1, 1);
      final record1 = FinancialRecordEntity(
        id: '1',
        userId: 'user123',
        recordType: RecordType.income,
        amount: 100.0,
        currency: 'USD',
        description: 'Salary',
        transactionDate: date,
        isRecurring: false,
      );
      final record2 = FinancialRecordEntity(
        id: '1',
        userId: 'user123',
        recordType: RecordType.income,
        amount: 100.0,
        currency: 'USD',
        description: 'Salary',
        transactionDate: date,
        isRecurring: false,
      );
      final record3 = FinancialRecordEntity(
        id: '2',
        userId: 'user2',
        recordType: RecordType.expense,
        amount: 50.0,
        currency: 'EUR',
        description: 'Groceries',
        transactionDate: DateTime(2024, 1, 2),
        isRecurring: true,
        recurringFrequency: 'monthly',
      );

      expect(record1, record2);
      expect(record1 == record3, isFalse);
    });
  });
}


