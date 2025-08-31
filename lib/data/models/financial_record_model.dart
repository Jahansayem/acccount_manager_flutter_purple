import 'package:account_manager/domain/entities/financial_record_entity.dart';
import 'package:account_manager/core/constants/enums.dart';

class FinancialRecordModel extends FinancialRecordEntity {
  FinancialRecordModel({
    required super.id,
    required super.userId,
    required super.recordType,
    required super.amount,
    required super.currency,
    required super.description,
    super.customerId,
    super.expenseCategoryId,
    required super.transactionDate,
    required super.isRecurring,
    super.recurringFrequency,
  });

  factory FinancialRecordModel.fromJson(Map<String, dynamic> json) {
    return FinancialRecordModel(
      id: json['id'],
      userId: json['user_id'],
      recordType: RecordType.values.firstWhere(
          (e) => e.toString().split('.').last == json['record_type']),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'],
      description: json['description'],
      customerId: json['customer_id'],
      expenseCategoryId: json['expense_category_id'],
      transactionDate: DateTime.parse(json['transaction_date']),
      isRecurring: json['is_recurring'],
      recurringFrequency: json['recurring_frequency'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'record_type': recordType.toString().split('.').last,
      'amount': amount,
      'currency': currency,
      'description': description,
      'customer_id': customerId,
      'expense_category_id': expenseCategoryId,
      'transaction_date': transactionDate.toIso8601String(),
      'is_recurring': isRecurring,
      'recurring_frequency': recurringFrequency,
    };
  }

  factory FinancialRecordModel.fromEntity(FinancialRecordEntity entity) {
    return FinancialRecordModel(
      id: entity.id,
      userId: entity.userId,
      recordType: entity.recordType,
      amount: entity.amount,
      currency: entity.currency,
      description: entity.description,
      customerId: entity.customerId,
      expenseCategoryId: entity.expenseCategoryId,
      transactionDate: entity.transactionDate,
      isRecurring: entity.isRecurring,
      recurringFrequency: entity.recurringFrequency,
    );
  }
}
