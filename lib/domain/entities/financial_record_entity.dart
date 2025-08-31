import 'package:hive/hive.dart';
import 'package:account_manager/core/constants/enums.dart';

// part 'financial_record_entity.g.dart';

@HiveType(typeId: 8)
class FinancialRecordEntity extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final RecordType recordType;
  @HiveField(3)
  final double amount;
  @HiveField(4)
  final String currency;
  @HiveField(5)
  final String description;
  @HiveField(6)
  final String? customerId;
  @HiveField(7)
  final String? expenseCategoryId;
  @HiveField(8)
  final DateTime transactionDate;
  @HiveField(9)
  final bool isRecurring;
  @HiveField(10)
  final String? recurringFrequency;

  FinancialRecordEntity({
    required this.id,
    required this.userId,
    required this.recordType,
    required this.amount,
    required this.currency,
    required this.description,
    this.customerId,
    this.expenseCategoryId,
    required this.transactionDate,
    required this.isRecurring,
    this.recurringFrequency,
  });
}
